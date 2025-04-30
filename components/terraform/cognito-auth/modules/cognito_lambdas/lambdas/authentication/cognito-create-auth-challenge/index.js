exports.handler = async (event) => {
  const code = Math.floor(100000 + Math.random() * 900000).toString();
  if (!event.response) event.response = {};

  event.response.publicChallengeParameters = { code };
  event.response.privateChallengeParameters = { answer: code };
  event.response.challengeMetadata = 'CODE_CHALLENGE';

  console.log(`Generated challenge code for ${event.userName}: ${code}`);

  return event;
};
