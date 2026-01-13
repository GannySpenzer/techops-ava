/**
 * Lambda handler for pre-token generation
 * @param {Object} event - The Lambda event object
 * @returns {Object} The event object
 */
export const handler = async (event) => {

  console.log('Pre-token generation trigger:', JSON.stringify(event, null, 2));

  const instance = event.request.clientMetadata?.instance;
  const context = event.request.clientMetadata?.context;
  const application = event.request.clientMetadata?.application;

  let scopesToAdd = [
    application,
    instance ? `urn:operix:env:${process.env.ENVIRONMENT}:${instance}` : `urn:operix:env:${process.env.ENVIRONMENT}`,
    ...(typeof context === 'string' ? context.split(' ').filter(Boolean) : [])
  ];

  console.log('Scopes to add:', scopesToAdd);

  event.response = {
    ...event.response,
    claimsAndScopeOverrideDetails: {
      accessTokenGeneration: {
        scopesToAdd,
        claimsToSuppress: [
          'cognito:groups'
        ]
      }
    }
  };

  return event;
};