exports.handler = async (event) => {
  if (!event.request) event.request = {};
  console.log('Pre token generation event:', JSON.stringify(event, null, 2));

  const userAttributes = event.request.userAttributes || {};
  const application = userAttributes['custom:application'];

  if (!application) {
    console.warn('No application attribute found for user');
    return event;
  }

  // Convert application string to scope format
  // Format: api/{application}.{permission}
  const applications = application.split(',').map(app => app.trim());
  const scopes = applications.flatMap(app => [
    `api/${app}.read`,
    `api/${app}.write`
  ]);

  event.response = {
    claimsOverrideDetails: {
      claimsToAddOrOverride: {
        scope: scopes.join(' '),
        application: application, // Add original application attribute
        // Include resource server identifier in token
        resource: 'api'
      }
    }
  };

  console.log('Modified token claims:', JSON.stringify(event.response, null, 2));
  return event;
};
