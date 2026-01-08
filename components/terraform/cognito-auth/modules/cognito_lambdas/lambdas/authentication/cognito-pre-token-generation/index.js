/**
 * Lambda handler for pre-token generation
 * @param {Object} event - The Lambda event object
 * @returns {Object} The event object
 */
export const handler = async (event) => {

  console.log('Pre-token generation trigger:', JSON.stringify(event, null, 2));

  const instance = event.request.clientMetadata?.instance || event.request.userAttributes['custom:instances'];
  const context = event.request.clientMetadata?.context;

  let scopesToAdd = [
    event.request.clientMetadata?.application || event.request.userAttributes['custom:applications'],
    instance ? `urn:operix:env:${process.env.ENVIRONMENT}:${instance}` : `urn:operix:env:${process.env.ENVIRONMENT}`,
    ...(typeof context === 'string' ? context.split(' ').filter(Boolean) : [])
  ];

  event.response = {
    ...event.response,
    claimsAndScopeOverrideDetails: {
      accessTokenGeneration: {
        scopesToAdd,
        scopesToSuppress: [
          'cognito:groups'
        ]
      }
    }
  };

  return event;
};