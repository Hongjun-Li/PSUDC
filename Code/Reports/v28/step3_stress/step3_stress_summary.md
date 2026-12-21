# Hybrid40 combined stress test

Hours 4704–4776 | 72 hours | 40 °C FWS setpoint

**Rule - stress (PASS)**. FWS peaked at 40.001 °C, with 15.00 h above 40 °C and 0.00 h above 41 °C. Unmet cooling was 0.344631 MWh (0.0319141% of IT energy). Peak counts were 4 chillers and 2 wet cells. Time to FWS ≤ 40.2 °C after release was 0.00 h.

**Proposed - stress (PASS)**. FWS peaked at 40.216 °C, with 32.33 h above 40 °C and 0.00 h above 41 °C. Unmet cooling was 0.407833 MWh (0.0377669% of IT energy). Peak counts were 4 chillers and 2 wet cells. Time to FWS ≤ 40.2 °C after release was 0.00 h.

**Rule - normal (WARN)**. Estimated unmet cooling was 0.1915% of IT energy.

**Proposed - normal (WARN)**. Estimated unmet cooling was 0.1914% of IT energy.

**Sampling sensitivity for Rule - stress.** Using only hourly samples changes the estimated unmet fraction from 0.0319% to 0.1915%. Interpolating hourly samples can spread short spikes across adjacent hours. The difference in warnings alone does not demonstrate a reliability improvement.

**Sampling sensitivity for Proposed - stress.** Using only hourly samples changes the estimated unmet fraction from 0.0378% to 0.1911%. Interpolating hourly samples can spread short spikes across adjacent hours. The difference in warnings alone does not demonstrate a reliability improvement.

**Proposed - stress relative to Rule - stress**. Cooling electricity changed by -160.07 MWh (-61.01%), hourly peak by -238.8 kW, PUE by -0.1482 and potable water by +152.20 m³.

**Rule - stress relative to Rule - normal**. Cooling electricity changed by +9.31 MWh (+3.68%), hourly peak by +136.5 kW, PUE by +0.0086 and potable water by -139.01 m³.

The two-cell cap limits wet heat rejection. Relative to normal operation, wet heat rejection changed by -97.51 MWh thermal, dry rejection by +97.83 MWh thermal and chiller output by +0.04 MWh thermal. The simultaneous outage prevents attributing these changes to the water restriction alone.

**Proposed - stress relative to Proposed - normal**. Cooling electricity changed by +51.99 MWh (+103.36%), hourly peak by +2737.5 kW, PUE by +0.0481 and potable water by -297.13 m³.

The two-cell cap limits wet heat rejection. Relative to normal operation, wet heat rejection changed by -180.58 MWh thermal, dry rejection by +220.48 MWh thermal and chiller output by +199.82 MWh thermal. The simultaneous outage prevents attributing these changes to the water restriction alone.

The grid emergency removes one of five chillers, leaving four available including the spare. Electricity prices are unchanged. The wet-cell limit represents roughly 50% availability, not a fixed water volume. The chiller curves conservatively omit efficiency gains from warmer CHW supply.

Native sample intervals in minutes are Rule - normal 60, Rule - stress 10, Proposed - normal 60, Proposed - stress 10. Continuous signals are interpolated to 10 minutes and discrete states are held. Short transients between samples may be missed. Peaks use clock-hour energy differences. Recovery is zero if FWS is already at or below 40.2 °C at release.
