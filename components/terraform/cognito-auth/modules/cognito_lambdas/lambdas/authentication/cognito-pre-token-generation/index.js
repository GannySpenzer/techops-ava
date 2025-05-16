/**
 * Pre-Token Generation Lambda for validating and enhancing JWT scopes
 * - Validates requested application and instance against user attributes
 * - Generates appropriate URN scopes for the JWT token
 */
const handler = async (event) => {
  console.debug('[DEBUG] pre-token-generation - Event received:', JSON.stringify(event, null, 2));
  
  try {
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
    const clientMetadata = event.request.clientMetadata || {};
    
    console.debug('[DEBUG] pre-token-generation - User attributes:', JSON.stringify(userAttributes, null, 2));
    console.debug('[DEBUG] pre-token-generation - Client metadata:', JSON.stringify(clientMetadata, null, 2));
    
    const userApplication = userAttributes['custom:application'];
    const userInstance = userAttributes['custom:instance'];
    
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
    
    const urnScopes = [];
    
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
    
    console.debug('[DEBUG] pre-token-generation - Generated URN scopes:', urnScopes);

    // Set the response with the generated scopes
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
    
    console.error(`[pre-token-generation] ${error.message}`);
    return event;
  }
};

/**
 * Validates that the requested application and instance match the user's attributes
 * or that the user is authorized to access the requested resources
 */
function validateRequest(userApplication, userInstance, requestedApp, requestedInstance) {
  if (!userApplication || !userInstance || !requestedApp || !requestedInstance) {
    console.debug('[DEBUG] pre-token-generation - Missing required parameters for validation');
    return false;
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
