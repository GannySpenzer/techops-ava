const handler = async (event) => {
  console.debug('[DEBUG] verify-auth-challenge - Event received:', JSON.stringify(event, null, 2));
  
  try {
    // Validate event structure
    if (!event?.request?.privateChallengeParameters) {
      console.error('[ERROR] verify-auth-challenge - Missing required challenge parameters:', JSON.stringify(event, null, 2));
      throw new Error('Invalid event structure: missing privateChallengeParameters');
    }

    const expectedAnswer = event.request.privateChallengeParameters.answer;
    if (typeof expectedAnswer !== 'string') {
      console.error('[ERROR] verify-auth-challenge - Missing or invalid answer in challenge parameters');
      throw new Error('Invalid challenge parameters: missing answer');
    }

    const userAnswer = event.request?.challengeAnswer;
    console.debug('[DEBUG] verify-auth-challenge - Expected answer:', expectedAnswer, 'User answer:', userAnswer);

    event.response = event.response || {};
    event.response.answerCorrect = userAnswer === expectedAnswer;

    console.debug(`[DEBUG] verify-auth-challenge - Challenge verification result: ${event.response.answerCorrect}`);
    return event;
  } catch (error) {
    console.error('[ERROR] verify-auth-challenge -', error);
    error.message = `[verify-auth-challenge] ${error.message}`;
    throw error;
  }
};

module.exports = { handler };
