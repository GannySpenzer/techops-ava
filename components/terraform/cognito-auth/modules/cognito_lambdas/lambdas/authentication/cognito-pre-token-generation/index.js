/**
 * Lambda handler for pre-token generation
 * @param {Object} event - The Lambda event object
 * @returns {Object} The event object
 */
export const handler = async (event) => {
    console.log('Pre-token generation trigger:', JSON.stringify(event, null, 2));
    const { app, company, account, instance, impersonatedBy } = event.request.clientMetadata;
    if (!app || !company || !account) {
        throw new Error('Invalid scope has been requested');
    }

    const scopesToAdd = [
        `urn:operix:app:${app}`,
        `urn:operix:company:${company}`,
        `urn:operix:account:${account}`,
         instance ? `urn:operix:env:${process.env.ENVIRONMENT}:${instance}` : `urn:operix:env:${process.env.ENVIRONMENT}`,
    ];

    event.response = {
        ...event.response,
        claimsAndScopeOverrideDetails: {
            accessTokenGeneration: {
                scopesToAdd,
                scopesToSuppress: ["aws.cognito.signin.user.admin"],
                claimsToAddOrOverride: {...impersonatedBy && { 'custom:impersonated_by': impersonatedBy }}
            }
        }
    };

    return event;
}; 