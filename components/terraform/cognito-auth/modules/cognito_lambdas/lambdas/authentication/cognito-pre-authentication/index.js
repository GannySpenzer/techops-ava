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
 * Lambda handler for Pre-Authentication trigger in AWS Cognito.
 * @param {Object} event - The Lambda event object
 * @returns {Object} The event object with updated response
 */
export const handler = async (event) => {

  console.log('Pre-Authentication trigger:', JSON.stringify(event, null, 2));

  if (event.request.validationData) {

    const {application} = event.request.validationData;
    const userApplications = event.request.userAttributes?.['custom:applications'] || '';
    const userGroups = await getUserGroups(event);

    const applicationsFromGroups = userGroups.length
      ? userGroups
      : [];

    const applicationsFromAttributes = userApplications?.length
      ? userApplications.split(' ')
      : [];

    const availableApplications = applicationsFromGroups.length
      ? applicationsFromGroups
      : applicationsFromAttributes;

    if (! availableApplications.includes(application)) {
      throw new Error(`User does not have access to application: ${application}, available applications: ${availableApplications.join(', ')}`);
    }
  }

  return event;
};