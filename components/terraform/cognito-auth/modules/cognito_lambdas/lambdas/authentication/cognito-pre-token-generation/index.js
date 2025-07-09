/**
 * Lambda handler for pre-token generation
 * @param {Object} event - The Lambda event object
 * @returns {Object} The event object
 */
export const handler = async (event) => {

  console.log('Pre-token generation trigger:', JSON.stringify(event, null, 2));

  let scopesToAdd = [];
  let scopesToSuppress = [];

  const application = event.request.userAttributes['custom:applications'];
  const instance = event.request.userAttributes['custom:instances'];
  const context = event.request.clientMetadata ? event.request.clientMetadata['context'] : undefined;

  scopesToAdd = [
    application,
    instance ? `urn:operix:env:${process.env.ENVIRONMENT}:${instance}` : `urn:operix:env:${process.env.ENVIRONMENT}`,
    ...(typeof context === 'string' ? context.split(' ').filter(Boolean) : [])
  ];

  if (! event.request.clientMetadata || event.request.clientMetadata['scope'] !== 'MANAGE') {

    scopesToSuppress = ["aws.cognito.signin.user.admin"];
  }

  event.response = {
    ...event.response,
    claimsAndScopeOverrideDetails: {
      accessTokenGeneration: {
        scopesToAdd,
        scopesToSuppress
      }
    }
  };

  return event;
};