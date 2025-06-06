/**
 * Lambda handler for CreateAuthChallenge trigger
 * @param {Object} event - The Lambda event object
 * @returns {Object} The event object with updated response
 */
export const handler = async (event) => {
    console.log('CreateAuthChallenge trigger:', JSON.stringify(event, null, 2));
    
    event.response.publicChallengeParameters = {
        text: 'Enter impersonation parameters:'
    };

    return event;
}; 