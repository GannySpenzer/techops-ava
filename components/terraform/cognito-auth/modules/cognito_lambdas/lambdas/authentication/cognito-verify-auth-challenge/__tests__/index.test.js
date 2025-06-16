import { handler } from '../index.js';

describe('VerifyAuthChallengeResponse Lambda', () => {
    const mockEvent = {
        request: {
            clientMetadata: {},
            challengeAnswer: '',
        },
        response: {}
    };

    const userAttributes = {
        'custom:application': 'urn:operix:app:custom_portal',
        'custom:instance': 'test'
    };

    test('should verify successful AUTHENTICATE response', async () => {
        const event = {
            ...mockEvent,
            request: {
                clientMetadata: { 
                    application: 'urn:operix:app:custom_portal',
                    account: 'urn:operix:account:123',
                    company: 'urn:operix:company:456',
                    instance: 'test',
                 },
                challengeAnswer: 'AUTHENTICATE',
                userAttributes,
            }
        };

        const result = await handler(event);
        expect(result.response.answerCorrect).toBe(true);
    });

    test('should verify failed AUTHENTICATE response', async () => {
        const event = {
            ...mockEvent,
            request: {
                clientMetadata: { 
                    application: 'urn:operix:app:portal',
                    account: 'urn:operix:account:123',
                    company: 'urn:operix:company:456',
                    instance: 'test',
                 },
                challengeAnswer: 'AUTHENTICATE',
                userAttributes
            }
        };

        const result = await handler(event);
        expect(result.response.answerCorrect).toBe(false);
    });

    test('should verify empty AUTHENTICATE response', async () => {
        const event = {
            ...mockEvent,
            request: {
                challengeAnswer: 'AUTHENTICATE'
            }
        };

        const result = await handler(event);
        expect(result.response.answerCorrect).toBe(false);
    });

    test('should verify successful IMPERSONATE response', async () => {
        const event = {
            ...mockEvent,
            request: {
                clientMetadata: { 
                    application: 'urn:operix:app:custom_portal',
                    account: 'urn:operix:account:123',
                    company: 'urn:operix:company:456',
                    instance: 'test',
                },
                challengeAnswer: 'IMPERSONATE',
                userAttributes

            }
        };

        const result = await handler(event);
        expect(result.response.answerCorrect).toBe(true);
    });

    test('should verify successful MANAGE response', async () => {
        const event = {
            ...mockEvent,
            request: {
                challengeAnswer: 'MANAGE'
            }
        };
        const result = await handler(event);
        expect(result.response.answerCorrect).toBe(true);
    });
}); 