/**
 * Authentication Service
 * Handles Apple Sign-In and Google OAuth verification
 */

import jwt from 'jsonwebtoken';
import { OAuth2Client } from 'google-auth-library';
import appleSignin from 'apple-signin-auth';

const JWT_SECRET = process.env.JWT_SECRET || 'insightsphere-secret-key-change-in-production';
const JWT_EXPIRES_IN = '30d'; // 30 days

// Google OAuth Client
// Support both Web and iOS Client IDs
const googleClient = new OAuth2Client(process.env.GOOGLE_CLIENT_ID);
const GOOGLE_IOS_CLIENT_ID = process.env.GOOGLE_IOS_CLIENT_ID;

/**
 * Generate JWT token for authenticated user
 */
export function generateToken(userId: string, userType: 'registered' | 'anonymous' = 'registered'): string {
  return jwt.sign(
    { userId, userType },
    JWT_SECRET,
    { expiresIn: JWT_EXPIRES_IN }
  );
}

/**
 * Verify JWT token
 */
export function verifyToken(token: string): { userId: string; userType: string } {
  try {
    const decoded = jwt.verify(token, JWT_SECRET) as { userId: string; userType: string };
    return decoded;
  } catch (error) {
    throw new Error('Invalid or expired token');
  }
}

/**
 * Verify Apple Sign-In identity token
 */
export async function verifyAppleToken(identityToken: string): Promise<{
  sub: string;  // Apple's unique user ID
  email?: string;
}> {
  try {
    const decoded = await appleSignin.verifyIdToken(identityToken, {
      // Apple's client ID (your app's bundle identifier)
      audience: process.env.APPLE_CLIENT_ID || 'com.insightsphere.app',
      // Optional: verify issuer
      ignoreExpiration: false,
    });

    return {
      sub: decoded.sub,  // Apple's unique user ID
      email: decoded.email,
    };
  } catch (error) {
    console.error('Apple token verification failed:', error);
    throw new Error('Invalid Apple Sign-In token');
  }
}

/**
 * Verify Google OAuth ID token
 */
export async function verifyGoogleToken(idToken: string): Promise<{
  sub: string;  // Google's unique user ID
  email: string;
  name?: string;
  picture?: string;
}> {
  try {
    // Try verifying with both Web and iOS Client IDs
    // iOS app sends tokens signed with iOS Client ID
    const audiences = [
      process.env.GOOGLE_CLIENT_ID!,  // Web Client ID
    ];

    // Add iOS Client ID if configured
    if (GOOGLE_IOS_CLIENT_ID) {
      audiences.push(GOOGLE_IOS_CLIENT_ID);
    }

    console.log('🔍 Verifying Google token with audiences:', audiences.map(a => a?.substring(0, 20) + '...'));

    const ticket = await googleClient.verifyIdToken({
      idToken,
      audience: audiences,  // Accept tokens from both Web and iOS apps
    });

    const payload = ticket.getPayload();
    if (!payload) {
      throw new Error('Invalid Google token payload');
    }

    console.log('✅ Google token verified successfully:', {
      sub: payload.sub,
      email: payload.email,
      aud: payload.aud
    });

    return {
      sub: payload.sub,  // Google's unique user ID
      email: payload.email!,
      name: payload.name,
      picture: payload.picture,
    };
  } catch (error) {
    console.error('❌ Google token verification failed:', error);
    throw new Error('Invalid Google OAuth token');
  }
}
