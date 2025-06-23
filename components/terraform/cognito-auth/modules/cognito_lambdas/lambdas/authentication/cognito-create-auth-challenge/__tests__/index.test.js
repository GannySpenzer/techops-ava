import { handler } from '../index.js';

describe('CreateAuthChallenge Lambda', () => {
    const mockEvent = {
        request: {},
        response: {}
    };

    test('should set challenge parameters', async () => {
        const result = await handler(mockEvent);
        expect(result.response.publicChallengeParameters).toEqual({
            ANSWER: 'AUTHENTICATE|IMPERSONATE|MANAGE'
        });
    });
}); 