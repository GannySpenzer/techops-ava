exports.handler = async (event) => {
  const scopeList = ['app1', 'app2']; // Ideally derived from user data or DB

  event.response = {
    claimsOverrideDetails: {
      claimsToAddOrOverride: {
        scope: scopeList.join(' ')
      }
    }
  };

  return event;
};
