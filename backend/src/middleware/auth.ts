/**
 * Authentication Middleware
 * MVP: Simple user ID validation
 * Phase 2: Will integrate Apple Sign-In, Google OAuth, WeChat OAuth
 */

import { Request, Response, NextFunction } from 'express';

// Extend Express Request to include userId
declare global {
  namespace Express {
    interface Request {
      userId?: string;
    }
  }
}

/**
 * MVP: Extract user ID from header
 * For testing: Use X-User-Id header
 * Later: Will validate JWT tokens
 */
export function authenticateUser(req: Request, res: Response, next: NextFunction) {
  const userId = req.header('X-User-Id');

  if (!userId) {
    return res.status(401).json({
      error: 'Unauthorized',
      message: 'Missing user authentication. Please provide X-User-Id header.',
    });
  }

  // Validate UUID format
  const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
  if (!uuidRegex.test(userId)) {
    return res.status(401).json({
      error: 'Invalid user ID',
      message: 'User ID must be a valid UUID.',
    });
  }

  // Attach userId to request object
  req.userId = userId;
  next();
}

/**
 * Optional authentication - allows both authenticated and anonymous requests
 */
export function optionalAuth(req: Request, res: Response, next: NextFunction) {
  const userId = req.header('X-User-Id');

  if (userId) {
    const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
    if (uuidRegex.test(userId)) {
      req.userId = userId;
    }
  }

  next();
}
