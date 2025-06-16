import { CognitoIdentityProviderClient, AdminSetUserMFAPreferenceCommand } from '@aws-sdk/client-cognito-identity-provider';

const cognito = new CognitoIdentityProviderClient();

const MFA_TIMEOUTS = {
    TIME_5_MINUTES: 5 * 60 * 1000,
    TIME_30_DAYS: 30 * 24 * 60 * 60 * 1000
};

const isDevelopment = process.env.ENVIRONMENT === 'development';
const mfaTimeoutMs = isDevelopment ? MFA_TIMEOUTS.TIME_5_MINUTES : MFA_TIMEOUTS.TIME_30_DAYS;

/**
 * Sets the MFA status for a user
 * @param {Object} event - The Lambda event object
 * @param {boolean} isEnabled - Whether MFA should be enabled
 */
const setMfaStatus = async (event, isEnabled) => {
    console.log(`${isEnabled ? 'Enabling' : 'Disabling'} MFA preference for user ${event.userName}`);
    
    const mfaParams = {
        UserPoolId: event.userPoolId,
        Username: event.userName,
        SoftwareTokenMfaSettings: {
            Enabled: isEnabled,
            PreferredMfa: isEnabled
        },
    };

    await cognito.send(new AdminSetUserMFAPreferenceCommand(mfaParams));
};

/**
 * Lambda handler for pre-authentication
 * @param {Object} event - The Lambda event object
 * @returns {Object} The event object
 */
export const handler = async (event) => {
    console.log('Pre-authentication trigger:', JSON.stringify(event, null, 2));
  
    const { 'dev:custom:last_mfa_ts': lastMfaTs } = event.request.userAttributes;

    if (!lastMfaTs) { // user has no MFA set
      console.log('User has no MFA yet set');
      return event;
    }

    const shouldEnableMfa = event.request.validationData?.skipMfaIfPossible !== 'true' || 
                           Date.now() - Date.parse(lastMfaTs) >= mfaTimeoutMs;
    
    await setMfaStatus(event, shouldEnableMfa);

    return event;
}; 