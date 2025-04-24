exports.handler = async (event) => {
  // Auto-confirm users for backend service flow
  event.response.autoConfirmUser = true;
  event.response.autoVerifyEmail = true;

  return event;
};
