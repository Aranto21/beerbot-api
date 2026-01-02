/**
 * BeerBot API Handler - Adaptive Supply Chain Optimizer
 * Algorithm: Exponential Smoothing with Adaptive Safety Stock
 * Version: 1.0.0
 */

export default function handler(req, res) {
  const body = req.body || {};

  // ============================================================================
  // HANDSHAKE HANDLER
  // ============================================================================
  if (body.handshake === true) {
    return res.status(200).json({
      ok: true,
      student_email: "aranto@taltech.ee",
      algorithm_name: "AdaptiveChainOptimizer",
      version: "v1.0.0",
      supports: { blackbox: true, glassbox: false },
      message: "BeerBot ready",
      uses_llm: false,
      student_comment: "Exponential smoothing with adaptive safety stock and trend detection"
    });
  }

  // ============================================================================
  // WEEKLY DECISION HANDLER
  // ============================================================================
  const { mode, week, weeks_total, seed, weeks } = body;

  // Validate input
  if (!weeks || weeks.length === 0) {
    return res.status(200).json({
      orders: { retailer: 10, wholesaler: 10, distributor: 10, factory: 10 }
    });
  }

  // Calculate orders for each role
  const orders = {
    retailer: calculateOrder('retailer', weeks, mode),
    wholesaler: calculateOrder('wholesaler', weeks, mode),
    distributor: calculateOrder('distributor', weeks, mode),
    factory: calculateOrder('factory', weeks, mode)
  };

  return res.status(200).json({ orders });
}

/**
 * Calculate order quantity for a specific role using adaptive algorithm
 */
function calculateOrder(role, weeks, mode) {
  const lastWeek = weeks[weeks.length - 1];
  const roleData = lastWeek.roles[role];
  
  // Extract current state
  const inventory = roleData.inventory || 0;
  const backlog = roleData.backlog || 0;
  const incomingOrders = roleData.incoming_orders || 0;
  const arrivingShipments = roleData.arriving_shipments || 0;

  // ============================================================================
  // ALGORITHM PARAMETERS (tuned for Beer Game dynamics)
  // ============================================================================
  const ALPHA = 0.3;              // Smoothing factor for demand (0-1, higher = more responsive)
  const BETA = 0.2;               // Smoothing factor for trend (0-1)
  const TARGET_INVENTORY = 12;     // Desired inventory level
  const BACKLOG_MULTIPLIER = 1.5;  // Urgency factor for backlog
  const MIN_ORDER = 0;             // Minimum order quantity
  const MAX_ORDER = 100;           // Maximum order quantity (safety cap)

  // ============================================================================
  // DEMAND FORECASTING
  // ============================================================================
  
  // Calculate historical demand pattern
  const demandHistory = weeks.map(w => w.roles[role]?.incoming_orders || 0);
  
  // Exponential smoothing for demand forecast
  let smoothedDemand = demandHistory[0];
  let trend = 0;
  
  for (let i = 1; i < demandHistory.length; i++) {
    const previousSmoothed = smoothedDemand;
    smoothedDemand = ALPHA * demandHistory[i] + (1 - ALPHA) * (smoothedDemand + trend);
    trend = BETA * (smoothedDemand - previousSmoothed) + (1 - BETA) * trend;
  }
  
  // Forecast next period demand
  const forecastDemand = Math.max(0, Math.round(smoothedDemand + trend));

  // ============================================================================
  // ADAPTIVE SAFETY STOCK
  // ============================================================================
  
  // Calculate demand variability (standard deviation)
  const recentDemands = demandHistory.slice(-Math.min(8, demandHistory.length));
  const avgDemand = recentDemands.reduce((a, b) => a + b, 0) / recentDemands.length;
  const variance = recentDemands.reduce((sum, d) => sum + Math.pow(d - avgDemand, 2), 0) / recentDemands.length;
  const stdDev = Math.sqrt(variance);
  
  // Adaptive safety stock based on variability
  const safetyStock = Math.round(stdDev * 1.5);

  // ============================================================================
  // ORDER CALCULATION
  // ============================================================================
  
  // Net inventory position
  const netInventory = inventory + arrivingShipments - backlog;
  
  // Target inventory with safety stock
  const targetStock = TARGET_INVENTORY + safetyStock;
  
  // Basic order quantity to reach target
  let orderQty = forecastDemand + (targetStock - netInventory);
  
  // Backlog urgency: increase order if we have unfulfilled demand
  if (backlog > 0) {
    orderQty += Math.round(backlog * BACKLOG_MULTIPLIER);
  }
  
  // Damping factor to reduce oscillations (more important in later weeks)
  if (weeks.length > 5) {
    const recentOrders = weeks.slice(-3).map(w => w.orders?.[role] || 10);
    const avgRecentOrder = recentOrders.reduce((a, b) => a + b, 0) / recentOrders.length;
    
    // Blend current calculation with recent average to smooth
    orderQty = Math.round(0.7 * orderQty + 0.3 * avgRecentOrder);
  }

  // ============================================================================
  // CONSTRAINTS & VALIDATION
  // ============================================================================
  
  // Apply bounds
  orderQty = Math.max(MIN_ORDER, Math.min(MAX_ORDER, orderQty));
  
  // Ensure integer
  orderQty = Math.round(orderQty);
  
  return orderQty;
}
