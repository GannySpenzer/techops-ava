import {jest, expect, test, describe} from '@jest/globals';

// Mock the AWS SDK
const mockSend = jest.fn(() => ({
  Groups: [
    {
      GroupName: 'test-app'
    }
  ]
}));
const mockCognitoClient = jest.fn(() => ({
  send: mockSend
}));

jest.unstable_mockModule('@aws-sdk/client-cognito-identity-provider', () => ({
  CognitoIdentityProviderClient: mockCognitoClient,
  AdminListGroupsForUserCommand: jest.fn()
}));

const {
  CognitoIdentityProviderClient,
  AdminListGroupsForUserCommand
} = await import('@aws-sdk/client-cognito-identity-provider');
const {handler} = await import('../index.js');

describe('VerifyAuthChallengeResponse Lambda', () => {
    const mockEvent = {
        request: {
            clientMetadata: {},
            challengeAnswer: '',
        },
        response: {}
    };

    const userAttributes = {
        'custom:applications': 'urn:operix:app:custom_portal'
    };

    test('should verify successful AUTHENTICATE response', async () => {
        const event = {
            ...mockEvent,
            request: {
                clientMetadata: { 
                    application: 'urn:operix:app:custom_portal',
                    instance: 'test',
                    context: 'urn:operix:account:123 urn:operix:company:4563'
                 },
                challengeAnswer: 'AUTHENTICATE',
                userAttributes,
            }
        };

        const result = await handler(event);
        expect(result.response.answerCorrect).toBe(true);
    });

    
    test('should verify successful AUTHENTICATE (without context) response', async () => {
        const event = {
            ...mockEvent,
            request: {
                clientMetadata: { 
                    application: 'urn:operix:app:custom_portal',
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
                    context: 'urn:operix:account:123 urn:operix:company:4563',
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

    test('should verify invalid context response', async () => {
        const event = {
            ...mockEvent,
            request: {
                clientMetadata: { 
                    application: 'urn:operix:app:custom_portal',
                    context: 'test:context',
                    instance: 'test',
                },
                challengeAnswer: 'IMPERSONATE',
                userAttributes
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
                    context: 'urn:operix:account:123 urn:operix:company:4563',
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
                challengeAnswer: 'MANAGE',
                clientMetadata: { 
                    scope: 'MANAGE',
                },
            }
        };
        const result = await handler(event);
        expect(result.response.answerCorrect).toBe(true);
    });
}); 