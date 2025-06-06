import { CognitoIdentityProviderClient, AdminUpdateUserAttributesCommand } from '@aws-sdk/client-cognito-identity-provider';

const cognito = new CognitoIdentityProviderClient();

/**
 * Checks if this is the first request in the session
 * @param {Array} session - The session array
 * @returns {boolean} Whether this is the first request
 */
const isFirstRequest = (session) => session.length === 0;

/**
 * Checks if SRP authentication initialization was successful
 * @param {Array} session - The session array
 * @returns {boolean} Whether SRP authentication initialization was successful
 */
const isSrpRequest = (session) => session && session.length === 1 &&
    session[0].challengeName === 'SRP_A' && session[0].challengeResult === true;

/**
 * Checks if password verification was successful
 * @param {Array} session - The session array
 * @returns {boolean} Whether password verification was successful
 */
const isPasswordCheckSuccessfull = (session) => session && (session.length === 2 || session.length === 1) &&
    session.at(-1).challengeName === 'PASSWORD_VERIFIER' && session.at(-1).challengeResult === true;

/**
 * Checks if password and MFA verification were successful
 * @param {Array} session - The session array
 * @returns {boolean} Whether password and MFA verification were successful
 */
const isPasswordWithMfaCheckSuccessfull = (session) => session && session.length === 3 &&
    session[1].challengeName === 'PASSWORD_VERIFIER' && session[1].challengeResult === true &&
    session[2].challengeName === 'SOFTWARE_TOKEN_MFA' && session[2].challengeResult === true;

/**
 * Checks if impersonation challenge was successful
 * @param {Array} session - The session array
 * @returns {boolean} Whether impersonation challenge was successful
 */
const isImpersonationChallengeSuccessfull = (session) => session && session.length === 1 &&
    session[0].challengeName === 'CUSTOM_CHALLENGE' && session[0].challengeResult === true;

/**
 * Updates the last MFA timestamp for a user
 * @param {Object} event - The Lambda event object
 */
const updateLastMfaDate = async (event) => {
    const nowIso = new Date().toISOString();
    console.log('Updating MFA last date for the user:', event.userName);

    await cognito.send(new AdminUpdateUserAttributesCommand({
        UserPoolId: event.userPoolId,
        Username: event.userName,
        UserAttributes: [{ Name: 'dev:custom:last_mfa_ts', Value: nowIso }]
    }));
};

/**
 * Validates the requested scope against user attributes
 * @param {Object} event - The Lambda event object
 * @throws {Error} If the scope is invalid or user doesn't have required attributes
 */
const validateRequestedScope = (event) => {
    const { app, company, account, instance } = event.request.clientMetadata;

    if (!app || !company || !account) {
        throw new Error('Invalid scope has been requested');
    }

    const { 'dev:custom:applications': userApplications, 'dev:custom:instances': userInstances } = event.request.userAttributes;
    if (!userApplications) {
        throw new Error('User does not have any applications assigned');
    }

    const hasApplicationAccess = userApplications.split(' ').includes(app);
    if (!hasApplicationAccess) {
        throw new Error(`User does not have access to application: ${app}`);
    }

    if (instance) { // if request has instance in parameters
        if (!userInstances) {
            throw new Error('User does not have any instances assigned');
        }

        const hasInstanceAccess = userInstances.split(' ').includes(instance);
        if (!hasInstanceAccess) {
            throw new Error(`User does not have access to instance: ${instance}`);
        }
    }
};

const issueToken = (event) => {
    event.response.issueTokens = true;
    event.response.failAuthentication = false;
};

/**
 * Lambda handler for DefineAuthChallenge trigger
 * @param {Object} event - The Lambda event object
 * @returns {Object} The event object with updated response
 */
export const handler = async (event) => {
    console.log('DefineAuthChallenge trigger:', JSON.stringify(event, null, 2));
    const { session } = event.request;
    event.response.issueTokens = false;

    // Start impersonation flow
    if (isFirstRequest(session)) {
        event.response.challengeName = "CUSTOM_CHALLENGE";
    }
    // regular flow, SRP_A was successful, move to PASSWORD_VERIFIER
    else if (isSrpRequest(session)) {
        event.response.challengeName = "PASSWORD_VERIFIER";
    }
    else if (isPasswordCheckSuccessfull(session)) {
        validateRequestedScope(event);
        issueToken(event);
    }
    else if (isPasswordWithMfaCheckSuccessfull(session)) {
        await updateLastMfaDate(event);
        validateRequestedScope(event);
        issueToken(event);
    }
    else if (isImpersonationChallengeSuccessfull(session)) {
        validateRequestedScope(event);
        issueToken(event);
    }
    else {
        console.log('Authentication failed: Invalid challenge sequence or too many attempts');
        event.response.failAuthentication = true;
    }

    return event;
}; 