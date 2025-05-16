const validateAttributes = (request) => {
  console.debug('[DEBUG] pre-signup - Validating attributes:', JSON.stringify(request?.userAttributes, null, 2));
  
  if (!request?.userAttributes) {
    console.error('[ERROR] pre-signup - Missing userAttributes in request');
    throw new Error('Invalid request: missing userAttributes');
  }
  
  if (!request.userAttributes['custom:application']) {
    console.error('[ERROR] pre-signup - Missing application attribute');
    throw new Error('Application attribute is required');
  }
  
  if (!request.userAttributes['custom:instance']) {
    console.error('[ERROR] pre-signup - Missing instance attribute!!!');
    throw new Error('Instance attribute is required');
  }
  
  console.debug('[DEBUG] pre-signup - Attributes validation successful');
};

const handler = async (event) => {
  console.debug('[DEBUG] pre-signup - Event received:', JSON.stringify(event, null, 2));
  
  try {
    const { request } = event;
    validateAttributes(request);
    
    event.response = {
      autoConfirmUser: true,
      autoVerifyEmail: true,
      autoVerifyPhone: false
    };
    
    console.debug('[DEBUG] pre-signup - Processing completed successfully, response:', JSON.stringify(event.response, null, 2));
    return event;
  } catch (error) {
    console.error('[ERROR] pre-signup -', error);
    console.error(`[pre-signup] ${error.message}`);
    
    event.response = {
      autoConfirmUser: false,
      autoVerifyEmail: false,
      autoVerifyPhone: false
    };
    
    return event;
  }
};

module.exports = { handler };
