const generateCode = () => Math.floor(100000 + Math.random() * 900000).toString();

const handler = async (event) => {
  const code = generateCode();
  if (!event.response) event.response = {};

  event.response.publicChallengeParameters = { code };
  event.response.privateChallengeParameters = { answer: code };
  event.response.challengeMetadata = 'CODE_CHALLENGE';

  console.log(`Generated challenge code for ${event.userName}: ${code}`);

  return event;
};

// Use CommonJS exports for AWS Lambda compatibility
module.exports = { handler };
