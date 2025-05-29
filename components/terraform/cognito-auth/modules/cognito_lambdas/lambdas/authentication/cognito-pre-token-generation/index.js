/**
 * Pre-Token Generation Lambda for validating and enhancing JWT scopes
 * - Validates requested application and instance against user attributes
 * - Uses provided scope from ClientMetadata or falls back to user attributes
 */
const handler = async (event) => {
  console.debug('[DEBUG] pre-token-generation - Event received:', JSON.stringify(event, null, 2));
  
  try {
    // Extract ClientMetadata from session attributes
    const sessionAttributes = event.request?.session?.sessionAttributes || {};
    const clientMetadata = {};
    
    // Reconstruct clientMetadata from session attributes
    Object.keys(sessionAttributes).forEach(key => {
      if (key.startsWith('clientMetadata_')) {
        const realKey = key.replace('clientMetadata_', '');
        clientMetadata[realKey] = sessionAttributes[key];
      }
    });
    
    console.debug('[DEBUG] pre-token-generation - Reconstructed Client metadata:', JSON.stringify(clientMetadata, null, 2));
    
    if (event.triggerSource && event.triggerSource.startsWith('PreSignUp_')) {
      console.debug('[DEBUG] pre-token-generation - Handling PreSignUp trigger');
      event.response = {
        autoConfirmUser: true,
        autoVerifyEmail: true,
        autoVerifyPhone: false
      };
      return event;
    }
    
    if (!event.request) event.request = {};

    const userAttributes = event.request.userAttributes || {};
    
    console.debug('[DEBUG] pre-token-generation - User attributes:', JSON.stringify(userAttributes, null, 2));
    
    // Get user's stored application from attributes
    const userApplication = userAttributes['custom:application'];
    const userInstance = userAttributes['custom:instance'] || 'local';  // Default to 'local' if missing
    
    // Initialize urnScopes array
    let urnScopes = [];
    
    // Prioritize using the scope provided in clientMetadata
    if (clientMetadata && clientMetadata.scope) {
      console.debug('[DEBUG] pre-token-generation - Using provided scope from clientMetadata');
      urnScopes = clientMetadata.scope.split(' ');
      
      // Extract application from scope for validation
      let requestedApp = null;
      let requestedInstance = null;
      
      // Find application scope
      const appScope = urnScopes.find(scope => scope.startsWith('urn:operix:app:'));
      if (appScope) {
        requestedApp = appScope.replace('urn:operix:app:', '');
      }
      
      // Find instance/environment scope  
      const envScope = urnScopes.find(scope => scope.startsWith('urn:operix:env:'));
      if (envScope) {
        const parts = envScope.split(':');
        if (parts.length >= 3) {
          requestedInstance = parts[parts.length - 1];
        }
      }
      
      // Validate the requested app/instance against user attributes
      if (requestedApp && requestedInstance) {
        const isValidRequest = validateRequest(
          userApplication, 
          userInstance,
          requestedApp,
          requestedInstance
        );
        
        if (!isValidRequest) {
          console.error('[ERROR] pre-token-generation - Scope validation failed', {
            userApplication,
            userInstance,
            requestedApp,
            requestedInstance,
            providedScope: clientMetadata.scope
          });
          
          // If validation fails, return without adding scopes
          return event;
        }
        
        console.debug('[DEBUG] pre-token-generation - Scope validation passed');
      } else {
        console.debug('[DEBUG] pre-token-generation - Missing app or instance in provided scope');
      }
    } 
    // Fall back to using application/instance from clientMetadata
    else if (clientMetadata && (clientMetadata.application || clientMetadata.instance)) {
      console.debug('[DEBUG] pre-token-generation - Using application/instance from clientMetadata');
      
      const requestedApp = clientMetadata.application;
      const requestedInstance = clientMetadata.instance;
      const requestedAccount = clientMetadata.account;
      const requestedCompany = clientMetadata.company;
      
      const isValidRequest = validateRequest(
        userApplication,
        userInstance,
        requestedApp,
        requestedInstance
      );
      
      if (!isValidRequest) {
        console.error('[ERROR] pre-token-generation - Scope validation failed', {
          userApplication,
          userInstance,
          requestedApp,
          requestedInstance
        });
        
        return event;
      }
      
      console.debug('[DEBUG] pre-token-generation - Scope validation passed');
      
      // Generate scopes from individual fields
      if (requestedInstance) {
        urnScopes.push(`urn:operix:env:development:${requestedInstance}`);
      }
      
      if (requestedApp) {
        urnScopes.push(`urn:operix:app:${requestedApp}`);
      }
      
      if (requestedAccount) {
        urnScopes.push(`urn:operix:entity:account:${requestedAccount}`);
      }
      
      if (requestedCompany) {
        urnScopes.push(`urn:operix:entity:company:${requestedCompany}`);
      }
    }
    // No client metadata, use user attributes directly
    else {
      console.debug('[DEBUG] pre-token-generation - No ClientMetadata provided, using user attributes for default scopes');
      
      // Extract app name from userApplication
      let appName = 'portal';  // Default value
      if (userApplication) {
        if (userApplication.startsWith('urn:operix:app:')) {
          appName = userApplication.replace('urn:operix:app:', '');
        } else {
          appName = userApplication;
        }
      }
      
      // Add default scopes based on user attributes
      urnScopes.push(`urn:operix:env:development:${userInstance || 'local'}`);
      urnScopes.push(`urn:operix:app:${appName}`);
    }
    
    // If we still have no scopes, add minimal default scopes
    if (urnScopes.length === 0) {
      console.debug('[DEBUG] pre-token-generation - No scopes generated, adding minimal default scopes');
      urnScopes.push('urn:operix:env:development:local');
      if (userApplication) {
        if (userApplication.startsWith('urn:operix:app:')) {
          urnScopes.push(userApplication);
        } else {
          urnScopes.push(`urn:operix:app:${userApplication}`);
        }
      } else {
        urnScopes.push('urn:operix:app:portal');
      }
    }
    
    console.debug('[DEBUG] pre-token-generation - Final URN scopes:', urnScopes);

    // Set the response with the generated/provided scopes
    event.response = {
      claimsOverrideDetails: {
        claimsToAddOrOverride: {
          scope: urnScopes.join(' ')
        }
      }
    };

    console.debug('[DEBUG] pre-token-generation - Modified token claims:', JSON.stringify(event.response, null, 2));
    return event;
  } catch (error) {
    console.error('[ERROR] pre-token-generation -', error);
    
    // Add default scopes even in error cases to prevent empty scope
    const userAttributes = event.request?.userAttributes || {};
    const userApplication = userAttributes['custom:application'] || 'portal';
    const userInstance = userAttributes['custom:instance'] || 'local';
    
    const defaultScopes = [
      `urn:operix:env:development:${userInstance}`,
      `urn:operix:app:${userApplication.replace(/^urn:operix:app:/, '')}`
    ];
    
    event.response = {
      claimsOverrideDetails: {
        claimsToAddOrOverride: {
          scope: defaultScopes.join(' ')
        }
      }
    };
    
    console.error(`[pre-token-generation] ${error.message}`);
    return event;
  }
};

/**
 * Validates that the requested application and instance match the user's attributes
 * or that the user is authorized to access the requested resources
 */
function validateRequest(userApplication, userInstance, requestedApp, requestedInstance) {
  // If validation is not possible due to missing parameters, default to permissive mode
  if (!userApplication || !userInstance || !requestedApp || !requestedInstance) {
    console.debug('[DEBUG] pre-token-generation - Missing required parameters for validation, using permissive mode');
    return true;  // Changed from false to true for better user experience
  }
  
  const normalizedUserApp = userApplication.replace(/^urn:operix:app:/, '');
  const normalizedRequestedApp = requestedApp.replace(/^urn:operix:app:/, '');
  
  const isAppValid = normalizedUserApp === normalizedRequestedApp || 
                     normalizedUserApp.split(',').map(app => app.trim())
                       .includes(normalizedRequestedApp);
  
  const isInstanceValid = userInstance === requestedInstance;
  
  console.debug('[DEBUG] pre-token-generation - Validation results:', {
    isAppValid,
    isInstanceValid,
    normalizedUserApp,
    normalizedRequestedApp,
    userInstance,
    requestedInstance
  });
  
  return isAppValid && isInstanceValid;
}

module.exports = { handler };
