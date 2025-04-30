exports.handler = async (event) => {
  if (!event.request) event.request = {};
  if (!event.response) event.response = {};
  const expectedAnswer = event.request.privateChallengeParameters?.answer;
  const userAnswer = event.request.challengeAnswer;

  event.response.answerCorrect = userAnswer === expectedAnswer;
  return event;
};
