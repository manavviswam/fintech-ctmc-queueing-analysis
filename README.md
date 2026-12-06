# Stochastic Modeling of Digital Payment Gateway Traffic: Poisson Arrivals, CTMC Server Load & M/M/1 Queueing Analysis

**Course:** 221TMT100 - Probability and Stochastic Processes  
**Program:** M.Tech in Financial Engineering (Semester I), APJ Abdul Kalam Technological University (KTU)  
**Institution:** College of Engineering Trivandrum (CET)  
**Author:** Manav VS  

---

## Overview
This repository presents an end-to-end stochastic modeling framework applied to real-world digital payment gateway transaction logs (`25,000` sequential transactions). Using pure Base R, the pipeline evaluates arrival randomness, traffic splitting (thinning), continuous-time server congestion regimes, and single-server queueing delays across peak and off-peak operating windows.

## Syllabus Alignment (221TMT100)
- **Module 1 (Conditional Distributions, Correlation & CLT):** Conditional expectation $E[X \mid \text{Period}]$, independence check between inter-arrival spacing and transaction size ($r = -0.0111$), and Central Limit Theorem (CLT) Gaussian convergence of hourly transaction volumes.
- **Module 3 (Poisson & Renewal Processes):** Verification of exponential inter-arrival times ($ar{T} = 1.339\text{ s}$, $\lambda = 0.7469\text{ tx/s}$) and independent Poisson thinning into Standard Retail ($82.88\%$) and High-Value/Flagged ($17.12\%$) substreams.
- **Module 4A (Continuous-Time Markov Chains):** Empirical estimation of holding times, embedded jump probabilities, infinitesimal generator matrix $Q$, and long-run steady-state server occupancy $\pi$ via global flow balance ($\pi Q = 0$).
- **Module 4B (M/M/1 Queueing Systems):** Analytical evaluation of traffic intensity ($\rho = \lambda/\mu$), expected queue length ($L_q$), and expected waiting time ($W_q$) across Off-Peak ($\rho = 0.3806$) and Peak ($\rho = 0.9987$) regimes.

## Repository Structure
```text
fintech-ctmc-queueing-analysis/
|-- data/
|   `-- payment_gateway_traffic.csv          # Cleaned 25,000-row sequential transaction dataset
|-- scripts/
|   `-- psp_ctmc_queueing_analysis.R       # Self-contained Base R stochastic modeling pipeline
|-- results/
|   |-- 01_conditional_stats.csv           # Module 1 conditional expectations & arrival spacing
|   |-- 02_poisson_thinning.csv            # Module 3 arrival rates & thinned stream parameters
|   |-- 03_ctmc_generator_steady_state.csv # Module 4A CTMC holding times & stationary distribution
|   `-- 04_mm1_queue_metrics.csv           # Module 4B M/M/1 utilization & queue delay metrics
|-- figures/
|   |-- fig1_clt_hourly_arrivals.png       # Hourly volume distribution vs Normal CLT density
|   |-- fig2_exponential_interarrival.png  # Empirical inter-arrival times vs Exp(lambda)
|   |-- fig3_poisson_thinning.png          # Cumulative counting processes N(t) = N1(t) + N2(t)
|   |-- fig4_ctmc_steady_state.png         # Long-run stationary server state probabilities
|   `-- fig5_mm1_queue_delay.png           # Non-linear M/M/1 waiting time curve Wq vs rho
|-- report.md                              # Complete technical project report
|-- README.md                              # Repository documentation
`-- LICENSE                                # MIT License
```

## How to Run
Open R or RStudio in the repository root and run:
```r
source("scripts/psp_ctmc_queueing_analysis.R")
```
