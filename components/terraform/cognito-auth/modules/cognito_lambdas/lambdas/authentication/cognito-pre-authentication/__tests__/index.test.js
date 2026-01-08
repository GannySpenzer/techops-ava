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

describe('CreateAuthChallenge Lambda', () => {
  const mockEvent = {
    request: {
      userAttributes: {
        'custom:applications': 'test-app some-other-app',
      },
      validationData: {}
    },
    response: {}
  };

  test('should verify application', async () => {
    mockEvent.request.validationData.application = 'test-app';

    const result = await handler(mockEvent);
    expect(result).toEqual(mockEvent);
  });

  test('should throw exception', async () => {
    mockEvent.request.validationData.application = 'some-other-app';

    await expect(handler(mockEvent)).rejects.toThrow();
  });
});