import { jest, expect, test, describe } from '@jest/globals';
import { handler } from '../index.js';

describe('Pre-token Lambda Handler', () => {
  const mockEvent = {
    request: {
      clientMetadata: {
        app: 'test-app',
        company: 'test-company',
        account: 'test-account',
        instance: 'test-instance'
      }
    },
    response: {}
  };

  beforeEach(() => {
    process.env.ENVIRONMENT = 'test';
  });

  afterEach(() => {
    jest.clearAllMocks();
  });

  test('should add correct scopes when all metadata is provided', async () => {
    const result = await handler(mockEvent);

    expect(result.response.claimsAndScopeOverrideDetails).toBeDefined();
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration).toBeDefined();
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToAdd).toEqual([
      'urn:operix:app:test-app',
      'urn:operix:company:test-company',
      'urn:operix:account:test-account',
      'urn:operix:env:test:test-instance'
    ]);
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToSuppress).toEqual([
      'aws.cognito.signin.user.admin'
    ]);
  });

  test('should add correct scopes when instance is not provided', async () => {
    const eventWithoutInstance = {
      ...mockEvent,
      request: {
        ...mockEvent.request,
        clientMetadata: {
          ...mockEvent.request.clientMetadata,
          instance: undefined
        }
      }
    };

    const result = await handler(eventWithoutInstance);

    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToAdd).toEqual([
      'urn:operix:app:test-app',
      'urn:operix:company:test-company',
      'urn:operix:account:test-account',
      'urn:operix:env:test'
    ]);
  });

  test('should add impersonation claim when impersonatedBy is provided', async () => {
    const eventWithImpersonation = {
      ...mockEvent,
      request: {
        ...mockEvent.request,
        clientMetadata: {
          ...mockEvent.request.clientMetadata,
          impersonatedBy: 'admin-user'
        }
      }
    };

    const result = await handler(eventWithImpersonation);

    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.claimsToAddOrOverride).toEqual({
      'custom:impersonated_by': 'admin-user'
    });
  });

  test('should throw error when required metadata is missing', async () => {
    const invalidEvent = {
      request: {
        clientMetadata: {
          app: 'test-app'
          // Missing company and account
        }
      },
      response: {}
    };

    await expect(handler(invalidEvent)).rejects.toThrow('Invalid scope has been requested');
  });

  test('should handle empty clientMetadata', async () => {
    const emptyMetadataEvent = {
      request: {
        clientMetadata: {}
      },
      response: {}
    };

    await expect(handler(emptyMetadataEvent)).rejects.toThrow('Invalid scope has been requested');
  });
}); 