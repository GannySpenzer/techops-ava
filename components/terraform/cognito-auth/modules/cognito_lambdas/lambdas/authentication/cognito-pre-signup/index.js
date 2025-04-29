export const handler = async (event: any) => {
  const { request } = event;
  
  // Check for required custom attributes
  if (!request.userAttributes['custom:application']) {
    throw new Error('Application attribute is required');
  }
  
  if (!request.userAttributes['custom:tenant']) {
    throw new Error('Tenant attribute is required');
  }
  
  // If all checks pass, allow the sign-up
  return event;
};
