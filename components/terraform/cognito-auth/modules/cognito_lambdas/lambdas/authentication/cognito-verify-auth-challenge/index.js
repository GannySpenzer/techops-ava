/**
 * Lambda handler for VerifyAuthChallengeResponse trigger
 * @param {Object} event - The Lambda event object
 * @returns {Object} The event object with updated response
 */
export const handler = async (event) => {
    console.log('VerifyAuthChallengeResponse trigger:', JSON.stringify(event, null, 2));
    
    const { clientMetadata, challengeAnswer } = event.request;
    
    try {
        event.response.answerCorrect = !!(clientMetadata.impersonatedBy && challengeAnswer === 'some-token');
    } catch (error) {
        console.error('Authentication error:', error);
        event.response.answerCorrect = false;
    }

    return event;
}; 