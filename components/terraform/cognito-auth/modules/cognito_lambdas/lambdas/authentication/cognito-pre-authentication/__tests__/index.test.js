import { handler } from '../index.js';

describe('CreateAuthChallenge Lambda', () => {
    const mockEvent = {
        request: {
            userAttributes: {
                'custom:applications': 'test-app some-other-app',
                'custom:instances': 'test-instance'
            },
            validationData: {
                application: 'test-app',
                instance: 'test-instance'
            }
        },
        response: {}
    };

    test('should verify application', async () => {

        const result = await handler(mockEvent);
        expect(result).toEqual(mockEvent);
    });
}); 