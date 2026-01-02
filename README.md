# BeerBot API - Adaptive Supply Chain Optimizer

**Algorithm**: Exponential Smoothing with Adaptive Safety Stock and Trend Detection  
**Version**: 1.0.0  
**Mode**: BlackBox (can be extended to GlassBox)

## 🎯 Algorithm Overview

This BeerBot uses an **adaptive forecasting algorithm** to minimize costs in the Beer Game supply chain simulation:

### Key Features:
1. **Exponential Smoothing** - Forecasts demand using weighted historical data
2. **Trend Detection** - Identifies upward/downward demand patterns
3. **Adaptive Safety Stock** - Adjusts buffer inventory based on demand variability
4. **Oscillation Damping** - Reduces the "bullwhip effect" by smoothing orders
5. **Backlog Urgency** - Prioritizes fulfilling unfulfilled demand

### Algorithm Parameters:
- `ALPHA = 0.3` - Demand smoothing factor (responsiveness)
- `BETA = 0.2` - Trend smoothing factor
- `TARGET_INVENTORY = 12` - Base inventory target
- `BACKLOG_MULTIPLIER = 1.5` - Urgency factor for backlogs

## 📁 Project Structure

```
beerbot-api/
├── api/
│   └── decision.js       # Main API handler (copy decision.js here)
├── decision.js           # Source file
├── test-local.js         # Local testing script
├── package.json          # Dependencies
├── vercel.json           # Vercel configuration
└── README.md             # This file
```

## 🚀 Quick Start

### Step 1: Customize Your Email
Open `decision.js` and replace this line:
```javascript
student_email: "firstname.lastname@taltech.ee", // REPLACE WITH YOUR EMAIL
```

### Step 2: Set Up Vercel

1. Create a free account at [vercel.com](https://vercel.com)
2. Install Vercel CLI:
   ```bash
   npm install -g vercel
   ```

### Step 3: Deploy

1. Create the API directory structure:
   ```bash
   mkdir -p api
   cp decision.js api/decision.js
   ```

2. Login to Vercel:
   ```bash
   vercel login
   ```

3. Deploy:
   ```bash
   vercel --prod
   ```

4. Your API will be available at:
   ```
   https://your-username-beerbot.vercel.app/api/decision
   ```

## 🧪 Testing Locally

Before deploying, test your algorithm:

```bash
node test-local.js
```

This will run:
- ✅ Handshake validation
- ✅ Week 1 decision
- ✅ Week 7 decision with history
- ✅ Determinism check

## 🔧 Testing on Vercel

### Test Handshake:
```bash
curl -X POST https://your-username-beerbot.vercel.app/api/decision \
  -H "Content-Type: application/json" \
  -d '{"handshake":true,"ping":"hello","seed":2025}'
```

Expected response:
```json
{
  "ok": true,
  "student_email": "your.email@taltech.ee",
  "algorithm_name": "AdaptiveChainOptimizer",
  "version": "v1.0.0",
  "supports": {"blackbox": true, "glassbox": false},
  "message": "BeerBot ready"
}
```

### Test Weekly Decision:
```bash
curl -X POST https://your-username-beerbot.vercel.app/api/decision \
  -H "Content-Type: application/json" \
  -d '{
    "mode":"blackbox",
    "week":1,
    "weeks_total":36,
    "seed":2025,
    "weeks":[
      {
        "week":1,
        "roles":{
          "retailer":{"inventory":12,"backlog":0,"incoming_orders":14,"arriving_shipments":8},
          "wholesaler":{"inventory":20,"backlog":0,"incoming_orders":10,"arriving_shipments":12},
          "distributor":{"inventory":25,"backlog":0,"incoming_orders":8,"arriving_shipments":10},
          "factory":{"inventory":30,"backlog":0,"incoming_orders":12,"arriving_shipments":15}
        },
        "orders":{"retailer":10,"wholesaler":10,"distributor":10,"factory":10}
      }
    ]
  }'
```

Expected response:
```json
{
  "orders": {
    "retailer": 14,
    "wholesaler": 10,
    "distributor": 8,
    "factory": 12
  }
}
```

## 🎓 How the Algorithm Works

### 1. Demand Forecasting
```javascript
smoothedDemand = ALPHA * currentDemand + (1 - ALPHA) * (previousSmoothed + trend)
```

### 2. Safety Stock Calculation
```javascript
safetyStock = standardDeviation * 1.5
```
Adapts to demand volatility - higher variability = more safety stock

### 3. Order Quantity
```javascript
order = forecastDemand + (targetStock - netInventory) + backlogUrgency
```

### 4. Oscillation Damping (after week 5)
```javascript
order = 0.7 * calculatedOrder + 0.3 * averageRecentOrders
```
Prevents wild swings that amplify the bullwhip effect

## 📊 Performance Optimization

The algorithm is designed to:
- ✅ Minimize inventory holding costs
- ✅ Minimize backlog penalties
- ✅ Reduce oscillations and bullwhip effect
- ✅ Adapt to changing demand patterns
- ✅ Respond quickly to backlogs

## 🔍 Troubleshooting

### Common Issues:

1. **Timeout (>3 seconds)**
   - Algorithm is optimized for speed
   - All calculations are O(n) where n = number of weeks

2. **Invalid JSON**
   - Check that `decision.js` is properly formatted
   - Test locally first with `node test-local.js`

3. **Wrong Email Format**
   - Must end with `@taltech.ee`
   - Update in the handshake response

4. **Deployment Fails**
   - Ensure `api/decision.js` exists (not just `decision.js`)
   - Check `vercel.json` configuration

## 📈 Advanced: Tuning Parameters

You can experiment with these parameters in `decision.js`:

| Parameter | Default | Description | Effect if Increased |
|-----------|---------|-------------|---------------------|
| ALPHA | 0.3 | Demand smoothing | More responsive to recent demand |
| BETA | 0.2 | Trend smoothing | Stronger trend following |
| TARGET_INVENTORY | 12 | Base stock level | Higher inventory costs |
| BACKLOG_MULTIPLIER | 1.5 | Backlog urgency | Faster backlog clearing |

## 🏆 Success Criteria

Your BeerBot is ready when:
- ✅ Handshake returns valid JSON with `ok: true`
- ✅ Weekly decisions return 4 non-negative integers
- ✅ Response time < 3 seconds
- ✅ Same input produces same output (deterministic)
- ✅ Email ends with `@taltech.ee`

## 📝 License

MIT - Feel free to modify and improve!

## 🤝 Credits

Algorithm designed for TalTech Beer Game Simulation  
Based on supply chain optimization principles and exponential smoothing techniques
