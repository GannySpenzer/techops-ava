/**
 * Validates the requested scope against user attributes
 * @param {Object} event - The Lambda event object
 * @throws {Error} If the scope is invalid or user doesn't have required attributes
 */
const validateRequestedScope = (event) => {

  const prefix = 'urn:operix:';
  const {application, instance, context} = event.request.clientMetadata;

  if (!application || !application.startsWith(prefix)) {
    throw new Error('The requested application is invalid');
  }

  if (!context || typeof context !== 'string') {
    throw new Error('The requested context is missing');
  }

  for (const c of context.split(' ')) {
    if (!c.startsWith(prefix)) {
      throw new Error(`Invalid context value: ${c}`);
    }
  }

  const {
    'custom:applications': userApplications,
    'custom:instances': userInstances
  } = event.request.userAttributes;
  
  if (!userApplications) {
    throw new Error('User does not have any applications assigned');
  }

  const hasApplicationAccess = userApplications.split(' ').includes(application);
  if (!hasApplicationAccess) {
    throw new Error(`User does not have access to application: ${application}`);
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

      validateRequestedScope(event);

      event.response.answerCorrect = true;

    } else if (challengeAnswer === 'MANAGE') {

      if (clientMetadata) {
        throw new Error('Manage request should have NO ClientMetadata');
      }

      event.response.answerCorrect = true;

    } else {

      throw new Error('Invalid challenge answer');
    };

  } catch (error) {

    console.error('Authentication error:', error);
    event.response.answerCorrect = false;
  }

  return event;
};