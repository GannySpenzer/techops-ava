import { handler } from '../index.js';

describe('VerifyAuthChallengeResponse Lambda', () => {
    const mockEvent = {
        request: {
            clientMetadata: {},
            challengeAnswer: ''
        },
        response: {}
    };

    test('should verify correct challenge response', async () => {
        const event = {
            ...mockEvent,
            request: {
                clientMetadata: { impersonatedBy: 'test-user' },
                challengeAnswer: 'some-token'
            }
        };
        const result = await handler(event);
        expect(result.response.answerCorrect).toBe(true);
    });

    test('should reject incorrect challenge response', async () => {
        const event = {
            ...mockEvent,
            request: {
                clientMetadata: { impersonatedBy: 'test-user' },
                challengeAnswer: 'wrong-token'
            }
        };
        const result = await handler(event);
        expect(result.response.answerCorrect).toBe(false);
    });

    test('should handle missing impersonation metadata', async () => {
        const event = {
            ...mockEvent,
            request: {
                clientMetadata: {},
                challengeAnswer: 'some-token'
            }
        };
        const result = await handler(event);
        expect(result.response.answerCorrect).toBe(false);
    });
}); 