/**
 * Authentication Middleware
 * Supports both JWT tokens (registered users) and X-User-Id header (backwards compatible)
 */

import { Request, Response, NextFunction } from 'express';
import { verifyToken } from '../services/authService';

// Extend Express Request to include userId and userType
declare global {
  namespace Express {
    interface Request {
      userId?: string;
      userType?: string;
    }
  }
}

/**
 * Authenticate user with JWT token or X-User-Id header
 * Priority: Bearer token > X-User-Id header
 */
export function authenticateUser(req: Request, res: Response, next: NextFunction) {
  // Priority 1: Check for Bearer token (registered users)
  const authHeader = req.header('Authorization');
  if (authHeader?.startsWith('Bearer ')) {
    const token = authHeader.substring(7);
    try {
      const decoded = verifyToken(token);
      req.userId = decoded.userId;
      req.userType = decoded.userType;
      return next();
    } catch (error) {
      return res.status(401).json({
        error: 'Invalid token',
        message: 'Your session has expired. Please login again.',
      });
    }
  }

  // Priority 2: Check for X-User-Id header (backwards compatible)
  const userId = req.header('X-User-Id');
  if (userId) {
    const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
    if (uuidRegex.test(userId)) {
      req.userId = userId;
      req.userType = 'legacy';  // Mark as legacy auth
      return next();
    }
  }

  // No valid authentication found
  return res.status(401).json({
    error: 'Unauthorized',
    message: 'Please login to continue. Provide Authorization: Bearer <token> or X-User-Id header.',
  });
}

/**
 * Optional authentication - allows both authenticated and anonymous requests
 */
export function optionalAuth(req: Request, res: Response, next: NextFunction) {
  // Try Bearer token first
  const authHeader = req.header('Authorization');
  if (authHeader?.startsWith('Bearer ')) {
    const token = authHeader.substring(7);
    try {
      const decoded = verifyToken(token);
      req.userId = decoded.userId;
      req.userType = decoded.userType;
      return next();
    } catch (error) {
      // Invalid token, continue without auth
    }
  }

  // Try X-User-Id header
  const userId = req.header('X-User-Id');
  if (userId) {
    const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
    if (uuidRegex.test(userId)) {
      req.userId = userId;
      req.userType = 'legacy';
    }
  }

  next();  // Continue even if no auth
}
