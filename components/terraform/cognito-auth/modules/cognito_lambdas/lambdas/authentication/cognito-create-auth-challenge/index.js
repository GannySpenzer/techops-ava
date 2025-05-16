const generateCode = () => Math.floor(100000 + Math.random() * 900000).toString();

const handler = async (event) => {
  console.debug('[DEBUG] create-auth-challenge - Event received.:', JSON.stringify(event, null, 2));
  
  try {
    if (event.triggerSource && event.triggerSource.startsWith('PreSignUp_')) {
      console.debug('[DEBUG] create-auth-challenge - Handling PreSignUp trigger');
      event.response = {
        autoConfirmUser: true,
        autoVerifyEmail: true,
        autoVerifyPhone: false
      };
    } else {
      const code = generateCode();
      if (!event.response) event.response = {};

      console.debug('[DEBUG] create-auth-challenge - Generated code:', code);

      event.response.publicChallengeParameters = { code };
      event.response.privateChallengeParameters = { answer: code };
      event.response.challengeMetadata = 'CODE_CHALLENGE';
    }

    console.debug(`[DEBUG] create-auth-challenge - Generated response for user ${event.userName || 'unknown'}`);
    console.debug('[DEBUG] create-auth-challenge - Response:', JSON.stringify(event.response, null, 2));
    
    return event;
  } catch (error) {
    console.error('[ERROR] create-auth-challenge -', error);
    
    if (event.triggerSource && event.triggerSource.startsWith('PreSignUp_')) {
      event.response = {
        autoConfirmUser: false,
        autoVerifyEmail: false,
        autoVerifyPhone: false
      };
    } else {
      event.response = event.response || {};
    }
    
    console.error(`[create-auth-challenge] ${error.message}`);
    return event;
  }
};

module.exports = { handler };
