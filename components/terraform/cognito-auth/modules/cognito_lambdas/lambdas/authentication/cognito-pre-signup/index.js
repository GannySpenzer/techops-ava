const validateAttributes = (request) => {
  if (!request?.userAttributes) {
    console.error('Missing userAttributes in request');
    throw new Error('Invalid request: missing userAttributes');
  }
  
  if (!request.userAttributes['custom:application']) {
    throw new Error('Application attribute is required');
  }
  
  if (!request.userAttributes['custom:tenant']) {
    throw new Error('Tenant attribute is required');
  }
};

const handler = async (event) => {
  const { request } = event;
  validateAttributes(request);
  return event;
};

module.exports = { handler };
