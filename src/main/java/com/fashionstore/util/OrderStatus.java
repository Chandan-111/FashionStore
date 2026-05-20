package com.fashionstore.util;

public class OrderStatus {
    // PENDING has been removed. PLACED is the definitive starting state.
    public static final String PLACED = "PLACED";
    public static final String SHIPPED = "SHIPPED";
    public static final String DELIVERED = "DELIVERED";
    public static final String CANCELLED = "CANCELLED";

    /**
     * Enforces rigid finite-state machine transitions for operational integrity.
     */
    public static boolean isValidTransition(String currentStatus, String newStatus) {
        if (currentStatus == null || newStatus == null) return false;
        
        switch (currentStatus) {
            case PLACED:
                return newStatus.equals(SHIPPED) || newStatus.equals(CANCELLED);
            case SHIPPED:
                return newStatus.equals(DELIVERED);
            case DELIVERED:
            case CANCELLED:
                // Terminal states cannot be changed
                return false; 
            default:
                return false;
        }
    }
}
