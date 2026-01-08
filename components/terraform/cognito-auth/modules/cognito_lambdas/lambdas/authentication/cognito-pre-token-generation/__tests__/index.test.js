import { jest, expect, test, describe } from '@jest/globals';
import { handler } from '../index.js';

describe('Pre-token Lambda Handler', () => {
  const mockEvent = {
    request: {
      clientMetadata: {
        'instance': 'test-instance',
      },
      userAttributes: {
        'custom:applications': 'urn:operix:app:test-app'
      },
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
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToSuppress).toEqual(['cognito:groups']);
  });

  test('should add correct context when provided provided', async () => {
    const eventWithoutInstance = {
      ...mockEvent,
      request: {
        ...mockEvent.request,
        clientMetadata: {
          ...mockEvent.request.clientMetadata,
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
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToSuppress).toEqual(['cognito:groups']);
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
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToSuppress).toEqual(['cognito:groups']);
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
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToSuppress).toEqual(['cognito:groups']);
  });

  test('should have correct application and instance', async () => {
    const emptyMetadataEvent = {
      ...mockEvent,
      request: {
        ...mockEvent.request,
        clientMetadata: {
          application: 'urn:operix:app:test-app-metadata',
          instance: 'test-instance-metadata',
        }
      }
    };

    const result = await handler(emptyMetadataEvent);

    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToAdd).toEqual([
      'urn:operix:app:test-app-metadata',
      'urn:operix:env:test:test-instance-metadata',
    ]);
    expect(result.response.claimsAndScopeOverrideDetails.accessTokenGeneration.scopesToSuppress).toEqual(['cognito:groups']);
  });
});