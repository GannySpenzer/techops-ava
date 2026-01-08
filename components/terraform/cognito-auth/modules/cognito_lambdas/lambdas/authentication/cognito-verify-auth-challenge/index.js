import { CognitoIdentityProviderClient, AdminListGroupsForUserCommand } from '@aws-sdk/client-cognito-identity-provider';

const cognito = new CognitoIdentityProviderClient();

const getUserGroups = async (event) => {
  const input = {
    Username: event.userName,
    UserPoolId: event.userPoolId,
  };

  const command = new AdminListGroupsForUserCommand(input);
  const response = await cognito.send(command);

  return (response.Groups || []).map(group => group.GroupName)
};

/**
 * Validates the requested scope against user attributes
 * @param {Object} event - The Lambda event object
 * @throws {Error} If the scope is invalid or user doesn't have required attributes
 */
const isValidRequestedScope = (event) => {

  const prefix = 'urn:operix:';
  const {application, context} = event.request.clientMetadata;

  if (!application || !application.startsWith(prefix)) {
    throw new Error('The requested application is invalid');
  }

  if (context && context.length > 0) {
    for (const c of context.split(' ')) {
      if (!c.startsWith(prefix)) {
        throw new Error(`Invalid context value: ${c}`);
      }
    }
  }

  const userApplications = event.request.userAttributes?.['custom:applications'] || '';
  const userGroups = getUserGroups(event);
  
  const applicationsFromGroups = userGroups.length
    ? userGroups
    : [];

  const applicationsFromAttributes = userApplications?.length
    ? userApplications.split(' ')
    : [];

  const availableApplications = applicationsFromGroups.length
    ? applicationsFromGroups
    : applicationsFromAttributes;

  if (!availableApplications.includes(application)) {
    throw new Error(`User does not have access to application: ${application}, available applications: ${availableApplications.join(', ')}`);
  }

  return true;
};

/**
 * Lambda handler for VerifyAuthChallengeResponse trigger
 * @param {Object} event - The Lambda event object
 * @returns {Object} The event object with updated response
 */
export const handler = async (event) => {

  console.log('VerifyAuthChallengeResponse trigger:', JSON.stringify(event, null, 2));

  const {clientMetadata, challengeAnswer} = event.request;

  try {

    if (challengeAnswer === 'AUTHENTICATE' || challengeAnswer === 'IMPERSONATE') {

      event.response.answerCorrect = isValidRequestedScope(event);

    } else if (challengeAnswer === 'MANAGE') {

      event.response.answerCorrect = (! event.request.clientMetadata['scope'] || event.request.clientMetadata['scope'] === 'MANAGE');

    } else {

      throw new Error('Invalid challenge answer');
    }

  } catch (error) {

    console.error('Authentication error:', error);
    event.response.answerCorrect = false;
  }

  return event;
}