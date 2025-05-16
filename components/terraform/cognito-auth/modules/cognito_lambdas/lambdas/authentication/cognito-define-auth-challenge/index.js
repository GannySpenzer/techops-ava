const handler = async (event) => {
  console.debug('[DEBUG] define-auth-challenge - Event received:', JSON.stringify(event, null, 2));
  
  try {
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
    error.message = `[define-auth-challenge] ${error.message}`;
    throw error;
  }
};

module.exports = { handler };
