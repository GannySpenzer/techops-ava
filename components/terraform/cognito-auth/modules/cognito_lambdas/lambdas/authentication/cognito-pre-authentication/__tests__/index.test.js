import { jest, expect, test, describe } from '@jest/globals';

// Mock the AWS SDK
const mockSend = jest.fn();
const mockCognitoClient = jest.fn(() => ({
  send: mockSend
}));

jest.unstable_mockModule('@aws-sdk/client-cognito-identity-provider', () => ({
  CognitoIdentityProviderClient: mockCognitoClient,
  AdminSetUserMFAPreferenceCommand: jest.fn()
}));

const { CognitoIdentityProviderClient, AdminSetUserMFAPreferenceCommand } = await import('@aws-sdk/client-cognito-identity-provider');
const { handler } = await import('../index.js');

describe('Pre-auth Lambda Handler', () => {
  const mockEvent = {
    userName: 'test-user',
    userPoolId: 'test-pool',
    request: {
      userAttributes: {
        'dev:custom:last_mfa_ts': new Date().toISOString()
      },
      validationData: {}
    }
  };

  beforeEach(() => {
    process.env.ENVIRONMENT = 'test';
    jest.clearAllMocks();
  });

  test('should return event when user has no MFA set', async () => {
    const eventWithoutMfa = {
      ...mockEvent,
      request: {
        ...mockEvent.request,
        userAttributes: {}
      }
    };

    const result = await handler(eventWithoutMfa);
    expect(result).toEqual(eventWithoutMfa);
  });

  test('should enable MFA when skipMfaIfPossible is not true', async () => {
    const result = await handler(mockEvent);

    expect(AdminSetUserMFAPreferenceCommand).toHaveBeenCalledWith({
      UserPoolId: mockEvent.userPoolId,
      Username: mockEvent.userName,
      SoftwareTokenMfaSettings: {
        Enabled: true,
        PreferredMfa: true
      }
    });
    expect(result).toEqual(mockEvent);
  });

  test('should disable MFA when within timeout period and skipMfaIfPossible is true', async () => {
    const recentMfaEvent = {
      ...mockEvent,
      request: {
        ...mockEvent.request,
        validationData: {
          skipMfaIfPossible: 'true'
        }
      }
    };

    const result = await handler(recentMfaEvent);

    expect(AdminSetUserMFAPreferenceCommand).toHaveBeenCalledWith({
      UserPoolId: mockEvent.userPoolId,
      Username: mockEvent.userName,
      SoftwareTokenMfaSettings: {
        Enabled: false,
        PreferredMfa: false
      }
    });
    expect(result).toEqual(recentMfaEvent);
  });

  test('should enable MFA when outside timeout period and skipMfaIfPossible is true', async () => {
    const oldMfaEvent = {
      ...mockEvent,
      request: {
        ...mockEvent.request,
        userAttributes: {
          'dev:custom:last_mfa_ts': new Date(Date.now() - 31 * 24 * 60 * 60 * 1000).toISOString() // 31 days ago
        },
        validationData: {
          skipMfaIfPossible: 'true'
        }
      }
    };

    const result = await handler(oldMfaEvent);

    expect(AdminSetUserMFAPreferenceCommand).toHaveBeenCalledWith({
      UserPoolId: mockEvent.userPoolId,
      Username: mockEvent.userName,
      SoftwareTokenMfaSettings: {
        Enabled: true,
        PreferredMfa: true
      }
    });
    expect(result).toEqual(oldMfaEvent);
  });

  test('should use shorter timeout in development environment', async () => {
    process.env.ENVIRONMENT = 'development';
    
    const recentMfaEvent = {
      ...mockEvent,
      request: {
        ...mockEvent.request,
        userAttributes: {
          'dev:custom:last_mfa_ts': new Date(Date.now() - 4 * 60 * 1000).toISOString() // 4 minutes ago
        },
        validationData: {
          skipMfaIfPossible: 'true'
        }
      }
    };

    const result = await handler(recentMfaEvent);

    expect(AdminSetUserMFAPreferenceCommand).toHaveBeenCalledWith({
      UserPoolId: mockEvent.userPoolId,
      Username: mockEvent.userName,
      SoftwareTokenMfaSettings: {
        Enabled: false,
        PreferredMfa: false
      }
    });
    expect(result).toEqual(recentMfaEvent);
  });
}); 