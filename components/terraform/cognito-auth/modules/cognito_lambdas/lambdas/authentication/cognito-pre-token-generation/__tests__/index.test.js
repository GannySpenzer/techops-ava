import { jest, expect, test, describe } from '@jest/globals';
import { handler } from '../index.js';

describe('Pre-token Lambda Handler', () => {
  const mockEvent = {
    request: {
      userAttributes: {
        'custom:applications': 'urn:operix:app:test-app',
        'custom:instances': 'test-instance'
      },
      clientMetadata: {
        application: 'urn:operix:app:test-app',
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
      'urn:operix:env:test:test-instance'
    ]);
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToSuppress).toEqual([
      'aws.cognito.signin.user.admin'
    ]);
  });

  test('should add correct context when provided provided', async () => {
    const eventWithoutInstance = {
      ...mockEvent,
      request: {
        ...mockEvent.request,
        clientMetadata: {
          ...mockEvent.request.clientMetadata,
          instance: undefined,
          context: 'urn:operix:context:test-context'
        }
      }
    };

    const result = await handler(eventWithoutInstance);

    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToAdd).toEqual([
      'urn:operix:app:test-app',
      'urn:operix:env:test:test-instance',
      'urn:operix:context:test-context'
    ]);
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToSuppress).toEqual([
      'aws.cognito.signin.user.admin'
    ]);
  });

  test('should have the "manage" scope', async () => {
    const emptyMetadataEvent = {
      ...mockEvent,
      request: {
        ...mockEvent.request,
        clientMetadata: {
          ...mockEvent.request.clientMetadata,
          scope: 'MANAGE',
        }
      }
    };

    const result = await handler(emptyMetadataEvent);

    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToAdd).toEqual([
      'urn:operix:app:test-app',
      'urn:operix:env:test:test-instance',
    ]);
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToSuppress).toEqual([]);
  });

  test('should have correct scope for refresh token', async () => {
    const emptyMetadataEvent = {
      ...mockEvent,
      request: {
        ...mockEvent.request
      }
    };

    const result = await handler(emptyMetadataEvent);

    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToAdd).toEqual([
      'urn:operix:app:test-app',
      'urn:operix:env:test:test-instance',
    ]);
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToSuppress).toEqual([
      'aws.cognito.signin.user.admin'
    ]);
  });
}); 