const handler = async (event) => {
  console.debug('[DEBUG] define-auth-challenge - Event received:', JSON.stringify(event, null, 2));
  
  try {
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

    // Check if this is a CUSTOM_AUTH flow without challenges
    if (event.callerContext && event.callerContext.clientId && 
        event.request && event.request.session && event.request.session.length === 0) {
      console.debug('[DEBUG] define-auth-challenge - CUSTOM_AUTH flow detected, issuing tokens directly');
      event.response = {
        issueTokens: true,
        failAuthentication: false
      };
      return event;
    }

    if (!event.request) event.request = {};
    if (!event.response) event.response = {};
    const session = event.request.session || [];

    console.debug('[DEBUG] define-auth-challenge - Session info:', JSON.stringify(session, null, 2));

    if (session.length === 0) {
      console.debug('[DEBUG] define-auth-challenge - New session, creating first challenge');
      event.response.challengeName = 'CUSTOM_CHALLENGE';
      event.response.issueTokens = false;
      event.response.failAuthentication = false;
    } else if (session.slice(-1)[0].challengeResult === true) {
      console.debug('[DEBUG] define-auth-challenge - Challenge succeeded, issuing tokens');
      event.response.issueTokens = true;
      event.response.failAuthentication = false;
    } else if (session.length >= 3) {
      console.debug('[DEBUG] define-auth-challenge - Too many failed attempts, failing authentication');
      event.response.issueTokens = false;
      event.response.failAuthentication = true;
    } else {
      console.debug('[DEBUG] define-auth-challenge - Creating new challenge');
      event.response.challengeName = 'CUSTOM_CHALLENGE';
      event.response.issueTokens = false;
      event.response.failAuthentication = false;
    }

    console.debug('[DEBUG] define-auth-challenge - Response:', JSON.stringify(event.response, null, 2));
    return event;
  } catch (error) {
    console.error('[ERROR] define-auth-challenge -', error);
    
    // IMPORTANT: Return a properly formatted response instead of throwing
    // This prevents the "Unrecognizable lambda output" error
    if (event.triggerSource && event.triggerSource.startsWith('PreSignUp_')) {
      event.response = {
        autoConfirmUser: false,
        autoVerifyEmail: false,
        autoVerifyPhone: false
      };
    } else {
      event.response = event.response || {};
      event.response.issueTokens = false;
      event.response.failAuthentication = true;
    }
    
    console.error(`[define-auth-challenge] ${error.message}`);
    return event;  
  }
};

module.exports = { handler };
