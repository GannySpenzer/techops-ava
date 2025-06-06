import { jest } from '@jest/globals';

// Create mock functions first
const mockSend = jest.fn();
const mockCognitoClient = jest.fn().mockImplementation(() => ({
  send: mockSend
}));
const mockAdminUpdateUserAttributesCommand = jest.fn();

// Mock the AWS SDK module
jest.unstable_mockModule('@aws-sdk/client-cognito-identity-provider', () => ({
  CognitoIdentityProviderClient: mockCognitoClient,
  AdminUpdateUserAttributesCommand: mockAdminUpdateUserAttributesCommand
}));

// Import after mocking
const { CognitoIdentityProviderClient, AdminUpdateUserAttributesCommand } = await import('@aws-sdk/client-cognito-identity-provider');
const { handler } = await import('../index.js');

describe('DefineAuthChallenge Lambda', () => {
    const mockEvent = {
        request: {
            session: [],
            clientMetadata: {
                app: 'test-app',
                company: 'test-company',
                account: 'test-account'
            },
            userAttributes: {
                'dev:custom:applications': 'test-app some-other-app',
                'dev:custom:instances': 'test-instance'
            }
        },
        response: {}
    };

    test('should set CUSTOM_CHALLENGE for first request', async () => {
        const result = await handler(mockEvent);
        expect(result.response.challengeName).toBe('CUSTOM_CHALLENGE');
        expect(result.response.issueTokens).toBe(false);
    });

    test('should set PASSWORD_VERIFIER for SRP request', async () => {
        const event = {
            ...mockEvent,
            request: {
                ...mockEvent.request,
                session: [{
                    challengeName: 'SRP_A',
                    challengeResult: true
                }]
            }
        };
        const result = await handler(event);
        expect(result.response.challengeName).toBe('PASSWORD_VERIFIER');
    });

    test('should issue tokens for successful password verification', async () => {
        const event = {
            ...mockEvent,
            request: {
                ...mockEvent.request,
                session: [{
                    challengeName: 'PASSWORD_VERIFIER',
                    challengeResult: true
                }]
            }
        };
        const result = await handler(event);
        expect(result.response.issueTokens).toBe(true);
        expect(result.response.failAuthentication).toBe(false);
    });

    test('should fail authentication for invalid session', async () => {
        const event = {
            ...mockEvent,
            request: {
                ...mockEvent.request,
                session: [{
                    challengeName: 'INVALID_CHALLENGE',
                    challengeResult: false
                }]
            }
        };
        const result = await handler(event);
        expect(result.response.failAuthentication).toBe(true);
    });

    test('should update MFA timestamp and issue tokens after MFA verification', async () => {
        const eventWithMfa = {
          ...mockEvent,
          request: {
            ...mockEvent.request,
            session: [
              {
              },
              {
                challengeName: 'PASSWORD_VERIFIER',
                challengeResult: true
              },
              {
                challengeName: 'SOFTWARE_TOKEN_MFA',
                challengeResult: true
              }
            ]
          }
        };
  
        const result = await handler(eventWithMfa);
        expect(mockAdminUpdateUserAttributesCommand).toHaveBeenCalledWith({
          UserPoolId: mockEvent.userPoolId,
          Username: mockEvent.userName,
          UserAttributes: [{
            Name: 'dev:custom:last_mfa_ts',
            Value: expect.any(String)
          }]
        });
        expect(result.response.issueTokens).toBe(true);
        expect(result.response.failAuthentication).toBe(false);
      });
}); 