import { jest, expect, test, describe } from '@jest/globals';
import { handler } from '../index.js';

describe('Pre-token Lambda Handler', () => {
  const mockEvent = {
    request: {
      clientMetadata: {
        application: 'urn:operix:app:test-app',
        company: 'urn:operix:company:test-company',
        account: 'urn:operix:account:test-account',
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
      'urn:operix:account:test-account',
      'urn:operix:company:test-company',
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
      'urn:operix:account:test-account',
      'urn:operix:company:test-company',
      'urn:operix:env:test'
    ]);
  });

  test('should have default scope', async () => {
    const emptyMetadataEvent = {
      request: {},
      response: {}
    };

    const result = await handler(emptyMetadataEvent);

    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToAdd).toEqual([]);
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToSuppress).toEqual([]);
  });
}); 