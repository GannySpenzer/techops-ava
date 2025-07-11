/**
 * Lambda handler for Pre-Authentication trigger in AWS Cognito.
 * @param {Object} event - The Lambda event object
 * @returns {Object} The event object with updated response
 */
export const handler = async (event) => {

  console.log('Pre-Authentication trigger:', JSON.stringify(event, null, 2));

  if (event.request.validationData) {

    const {application, instance} = event.request.validationData;

    const {
      'custom:applications': userApplications,
      'custom:instances': userInstances
    } = event.request.userAttributes;

    if (!userApplications || !userApplications.split(' ').includes(application)) {
      throw new Error(`User does not have access to application: ${application}`);
    }

    if (instance && (!userInstances || !userInstances.split(' ').includes(instance))) {
      throw new Error(`User does not have access to instance: ${instance}`);
    }
  }

  return event;
};