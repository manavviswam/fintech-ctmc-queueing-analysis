# Technical Project Report: Stochastic Modeling of Digital Payment Gateway Traffic

**Course:** 221TMT100 - Probability and Stochastic Processes  
**Program:** M.Tech in Financial Engineering (ID8), APJ Abdul Kalam Technological University (KTU)  
**Submitted by:** Manav VS | College of Engineering Trivandrum (CET)  

---

## 1. Abstract & Problem Formulation
Digital payment gateways process continuous streams of asynchronous financial transactions characterized by random arrival bursts, heterogeneous transaction magnitudes, and finite server verification capacity. This study models `25,000` sequential electronic payment transactions using stochastic process theory to quantify arrival randomness, multi-tier risk routing, continuous-time server congestion states, and non-linear queueing latency.

## 2. Dataset Description
The empirical dataset (`payment_gateway_traffic.csv`) comprises `25,000` chronological payment records containing elapsed arrival timestamps (`Time` in seconds), transaction value (`Amount`), and anomaly/fraud classification (`Class`). Transactions are segmented into **Off-Peak Hours** (`17,539` transactions) and **Peak Hours** (`7,461` transactions), and partitioned into **Standard Retail** (`Amount < 100` and `Class == 0`) versus **High-Value/Flagged** streams.

## 3. Module-Wise Mathematical Methodology & Empirical Results

### 3.1 Module 1: Conditional Distributions, Independence & Central Limit Theorem
Let $X$ denote transaction amount and $T$ denote inter-arrival spacing. Conditional expectations $E[X \mid \text{Period}]$ and conditional arrival spacings demonstrate strong diurnal shifts between Off-Peak and Peak periods:

| Operating Period | Transactions ($N$) | Conditional Mean $E[X]$ | Std. Dev. ($\sigma_X$) | Median | High-Value Share | Mean Spacing (s) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| Off-Peak Hours | 17,539 | 67.22 | 188.71 | 15.95 | 15.41% | 1.642 |
| Peak Hours | 7,461 | 95.14 | 274.22 | 28.85 | 21.15% | 0.626 |

- **Arrival-Magnitude Independence:** The Pearson correlation between inter-arrival spacing and transaction amount is $r = -0.0111$, confirming that transaction arrival times are statistically independent of transaction size—a foundational assumption of compound and marked Poisson processes.
- **Central Limit Theorem (CLT):** Aggregating arrivals into hourly bins demonstrates convergence of hourly transaction counts toward a Gaussian distribution (visualized in `figures/fig1_clt_hourly_arrivals.png`).

### 3.2 Module 3: Poisson Arrival Process & Independent Thinning
Modeling total gateway arrivals $N(t)$ as a homogeneous Poisson process with rate $\lambda = N / T_{\text{total}} = 0.7469\text{ tx/sec}$ ($44.81\text{ tx/min}$), inter-arrival times follow an exponential density $f_T(t) = \lambda e^{-\lambda t}$ with theoretical mean $1/\lambda = 1.339\text{ s}$ (`figures/fig2_exponential_interarrival.png`).

Applying the **Poisson Thinning Theorem**, each arrival is independently routed to Standard Retail $N_1(t)$ with probability $p_1 = 0.8288$ or High-Value/Flagged verification $N_2(t)$ with probability $p_2 = 0.1712$, yielding two independent Poisson processes with rates $\lambda_1 = p_1\lambda$ and $\lambda_2 = p_2\lambda$:

| Stochastic Stream | Thinning Prob ($p_i$) | Rate $\lambda_i$ (tx/sec) | Rate $\lambda_i$ (tx/min) | Mean Inter-Arrival ($1/\lambda_i$) |
| :--- | :---: | :---: | :---: | :---: |
| Total Gateway Traffic $N(t)$ | 1.0000 | 0.7469 | 44.81 | 1.339 s |
| Standard Retail $N_1(t)$ | 0.8288 | 0.6190 | 37.14 | 1.615 s |
| High-Value/Flagged $N_2(t)$ | 0.1712 | 0.1279 | 7.67 | 7.820 s |

### 3.3 Module 4A: Continuous-Time Markov Chain (CTMC) Server Load Modeling
Gateway traffic intensity is modeled as a 3-state CTMC $X(t) \in \{1, 2, 3\}$ representing **State 1: Low Load** ($<30\text{ tx/min}$), **State 2: Moderate Load** ($30\text{--}55\text{ tx/min}$), and **State 3: Congested Load** ($>55\text{ tx/min}$). Estimating state holding rates $v_i = 1 / E[H_i]$ and embedded jump probabilities $P_{ij}$ produces the infinitesimal generator matrix $Q$ (in transitions/minute):

$$Q = \begin{bmatrix} -0.2031 & 0.1877 & 0.0153 \\ 0.3643 & -0.4786 & 0.1143 \\ 0.0134 & 0.1204 & -0.1338 \end{bmatrix}$$

Solving the global flow balance equations $\pi Q = \mathbf{0}$ subject to $\sum_{i=1}^3 \pi_i = 1$ yields the long-run stationary distribution:

| Server Load State | Exit Rate $v_i$ ($\text{min}^{-1}$) | Mean Holding Time | Stationary Prob ($\pi_i$) | Long-Run Minutes/Hr |
| :--- | :---: | :---: | :---: | :---: |
| State 1: Low ($<30$ tx/min) | 0.2031 | 4.92 min | 0.4741 (47.41%) | 28.45 min |
| State 2: Moderate ($30\text{--}55$ tx/min) | 0.4786 | 2.09 min | 0.2543 (25.43%) | 15.26 min |
| State 3: Congested ($>55$ tx/min) | 0.1338 | 7.48 min | 0.2716 (27.16%) | 16.30 min |

Notably, once the gateway enters State 3 (Congested), it exhibits strong persistence with a mean holding duration of `7.48 minutes`, accounting for `27.16%` of total operating time.

### 3.4 Module 4B: M/M/1 Queueing Performance Analysis
Modeling a single payment verification node with exponential service capacity $\mu = 1.60\text{ tx/sec}$ ($625\text{ ms}$ average processing time), steady-state queueing metrics ($\rho = \lambda/\mu < 1$) are evaluated across operating regimes:

| Regime | Arrival Rate $\lambda$ | Service Rate $\mu$ | Utilization ($\rho$) | Idle Prob ($P_0$) | Mean Queue ($L_q$) | Queue Wait ($W_q$) | Total Time ($W$) |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| Off-Peak Hours | 0.6090 tx/s | 1.60 tx/s | 0.3806 | 0.6194 | 0.234 tx | 384.1 ms | 1,009.1 ms |
| Peak Hours | 1.5980 tx/s | 1.60 tx/s | 0.9987 | 0.0013 | 792.725 tx | 496,077.1 ms | 496,702.1 ms |

## 4. Key Financial & Engineering Conclusions
1. **Non-Linear Congestion Risk:** While a single verification server handles Off-Peak traffic effortlessly ($W_q = 384.1\text{ ms}$ at $\rho = 38.06\%$), Peak Hour arrival intensity ($\lambda = 1.598\text{ tx/s}$) pushes utilization to $\rho = 99.87\%$, triggering explosive queue buildup ($L_q \approx 793$ pending transactions) as $1/(1-\rho) \to \infty$.
2. **Priority Routing via Poisson Thinning:** Because High-Value/Flagged transactions represent only $17.12\%$ of volume ($\lambda_2 = 0.1279\text{ tx/s}$) yet carry higher financial exposure, dedicating an isolated priority server to $N_2(t)$ guarantees sub-second risk screening without blocking Standard Retail throughput.
3. **Dynamic Auto-Scaling Triggers:** Because State 3 congestion persists for `7.48 minutes` on average once entered, infrastructure auto-scaling should trigger proactively during State 2 transitions rather than waiting for full queue saturation.
