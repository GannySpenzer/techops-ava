import {
  CognitoIdentityProviderClient,
  AdminUpdateUserAttributesCommand
} from '@aws-sdk/client-cognito-identity-provider';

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
 * Checks if custom challenge was successful
 * @param {Array} session - The session array
 * @returns {boolean} Whether custom challenge was successful
 */
const isCustomChallengeSuccessfull = (session) =>
  (session && session.length === 1 && session[0].challengeName === 'CUSTOM_CHALLENGE' && session[0].challengeResult === true) ||
  (session && session.length === 3 && session[2].challengeName === 'CUSTOM_CHALLENGE' && session[2].challengeResult === true);

/**
 * Updates the last MFA timestamp for a user
 * @param {Object} event - The Lambda event object
 */
const updateLastMfaDate = async (event) => {
  const cognito = new CognitoIdentityProviderClient();
  const nowIso = new Date().toISOString();
  console.log('Updating MFA last date for the user:', event.userName);

  await cognito.send(new AdminUpdateUserAttributesCommand({
    UserPoolId: event.userPoolId,
    Username: event.userName,
    UserAttributes: [{
      Name: 'custom:last_mfa_ts',
      Value: nowIso
    }]
  }));
};

/**
 * Handles the DefineAuthChallenge trigger for custom authentication
 * @param {Object} event - The Lambda event object
 * @returns {Object} The event object with updated response
 */
export const handler = async (event) => {
  
  console.log('DefineAuthChallenge trigger:', JSON.stringify(event, null, 2));
  
  const {session} = event.request;
  event.response.issueTokens = false;

  // Start impersonation flow
  if (isFirstRequest(session)) {
    event.response.challengeName = "CUSTOM_CHALLENGE";
  }
  // regular flow, SRP_A was successful, move to PASSWORD_VERIFIER
  else if (isSrpRequest(session)) {
    event.response.challengeName = "PASSWORD_VERIFIER";
  } else if (isPasswordCheckSuccessfull(session)) {
    event.response.challengeName = "CUSTOM_CHALLENGE";
  } else if (isPasswordWithMfaCheckSuccessfull(session)) {
    await updateLastMfaDate(event);
    event.response.challengeName = "CUSTOM_CHALLENGE";
  } else if (isCustomChallengeSuccessfull(session)) {
    event.response.issueTokens = true;
    event.response.failAuthentication = false;
  } else {
    console.log('Authentication failed: Invalid challenge sequence or too many attempts');
    event.response.failAuthentication = true;
  }

  return event;
}