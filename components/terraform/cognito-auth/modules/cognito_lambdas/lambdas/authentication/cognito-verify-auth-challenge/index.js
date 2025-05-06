const handler = async (event) => {
  // Validate event structure
  if (!event?.request?.privateChallengeParameters) {
    console.error('Missing required challenge parameters:', JSON.stringify(event, null, 2));
    throw new Error('Invalid event structure: missing privateChallengeParameters');
  }

  const expectedAnswer = event.request.privateChallengeParameters.answer;
  if (typeof expectedAnswer !== 'string') {
    console.error('Missing or invalid answer in challenge parameters');
    throw new Error('Invalid challenge parameters: missing answer');
  }

  const userAnswer = event.request?.challengeAnswer;

  event.response = event.response || {};
  event.response.answerCorrect = userAnswer === expectedAnswer;

  console.log(`Challenge verification result: ${event.response.answerCorrect}`);
  return event;
};

module.exports = { handler };
