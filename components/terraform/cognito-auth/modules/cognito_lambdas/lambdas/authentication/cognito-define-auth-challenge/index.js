const handler = async (event) => {
  console.debug('[DEBUG] define-auth-challenge - Event received:', JSON.stringify(event, null, 2));
  
  try {
    // Store ClientMetadata in session for later use in pre-token-generation
    if (event.request && event.request.clientMetadata) {
      if (!event.response) event.response = {};
      if (!event.response.sessionAttributes) event.response.sessionAttributes = {};
      
      // Store all the clientMetadata in sessionAttributes
      Object.keys(event.request.clientMetadata).forEach(key => {
        event.response.sessionAttributes[`clientMetadata_${key}`] = event.request.clientMetadata[key];
      });
      
      console.debug('[DEBUG] define-auth-challenge - Stored ClientMetadata in session for pre-token-generation', 
                    JSON.stringify(event.request.clientMetadata, null, 2));
    }

    // Handle PreSignUp trigger specifically
    if (event.triggerSource && event.triggerSource.startsWith('PreSignUp_')) {
      console.debug('[DEBUG] define-auth-challenge - Handling PreSignUp trigger');
      event.response = {
        autoConfirmUser: true,
        autoVerifyEmail: true,
        autoVerifyPhone: false
      };
      return event;
    }

    // For all authentication flows, always issue tokens directly without challenges
    console.debug('[DEBUG] define-auth-challenge - Auth flow detected, issuing tokens directly');
    event.response = event.response || {};
    event.response.issueTokens = true;
    event.response.failAuthentication = false;
    
    return event;
  } catch (error) {
    // Error handling remains the same
    console.error('[ERROR] define-auth-challenge -', error);
    event.response = event.response || {};
    event.response.issueTokens = false;
    event.response.failAuthentication = true;
    return event;
  }
};

module.exports = { handler };
