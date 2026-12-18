# QEDCore — Machine-Verified Mathematical Theorems & Scientific Papers

[![Site](https://img.shields.io/badge/QEDCore-qedcore.com-14171c)](https://qedcore.com)
[![Atlas](https://img.shields.io/badge/Knowledge%20Atlas-7789%20Statements-0f6b5b)](https://qedcore.com/atlas/)
[![Lean 4](https://img.shields.io/badge/Lean%204-523%20Standalone%20Theorems-2d5a8c)](theorems/)
[![License: MIT / CC BY 4.0](https://img.shields.io/badge/License-MIT%20%2F%20CC%20BY%204.0-blue.svg)](LICENSE)

Open-source flagship repository of **QEDCore** ([`qedcore.com`](https://qedcore.com)), unifying:
1. **`theorems/`** — Standalone Mathlib-only **Lean 4** library (`109` modules, **`523` machine-checked theorems**, `0 sorry`, `0 native_decide`) spanning analysis, algebra/ECDSA, optimization, dynamical systems, spectral graph theory, thermodynamics, and power-grid stability.
2. **`papers/`** — Published manuscripts (`manuscript.pdf`) and minimal standalone verification packages.
3. **`atlas/`** — Lean 4 theorem dependency graph (**`7789` statements**, **`1833` theorems**, **`15120` verified kernel edges** across **`196` modules**), visualized interactively at [`qedcore.com/atlas/`](https://qedcore.com/atlas/).
4. **`community/`** — Community-contributed Lean 4 theorems, verification audits, and extensions (never overwritten by automated upstream syncs).

## Standalone Lean 4 Mathematical Library (`theorems/`)

```bash
cd theorems
lake build QEDCore
```

| Lean 4 Module | Theorems |
| :--- | :---: |
| [`QEDCore.Principles.AsymptoticRegression`](theorems/QEDCore/Principles/AsymptoticRegression.lean) | `5` |
| [`QEDCore.Principles.ConservationAndSymmetry`](theorems/QEDCore/Principles/ConservationAndSymmetry.lean) | `10` |
| [`QEDCore.Principles.DyadicPropagation`](theorems/QEDCore/Principles/DyadicPropagation.lean) | `6` |
| [`QEDCore.Principles.EnvelopesAndScaling`](theorems/QEDCore/Principles/EnvelopesAndScaling.lean) | `7` |
| [`QEDCore.Principles.GraphLaplacianSpectra`](theorems/QEDCore/Principles/GraphLaplacianSpectra.lean) | `18` |
| [`QEDCore.Principles.LyapunovAndSOS`](theorems/QEDCore/Principles/LyapunovAndSOS.lean) | `14` |
| [`QEDCore.Principles.MatrixCertificates`](theorems/QEDCore/Principles/MatrixCertificates.lean) | `4` |
| [`QEDCore.Principles.PolynomialCertificates`](theorems/QEDCore/Principles/PolynomialCertificates.lean) | `5` |
| [`QEDCore.Principles.PowerGridStability`](theorems/QEDCore/Principles/PowerGridStability.lean) | `11` |
| [`QEDCore.Principles.RecursiveGluing`](theorems/QEDCore/Principles/RecursiveGluing.lean) | `33` |
| [`QEDCore.Principles.ShellsAndSpectra`](theorems/QEDCore/Principles/ShellsAndSpectra.lean) | `8` |
| [`QEDCore.Principles.SmoothPLOptimization`](theorems/QEDCore/Principles/SmoothPLOptimization.lean) | `11` |
| [`QEDCore.Principles.StronglyConvexGluing`](theorems/QEDCore/Principles/StronglyConvexGluing.lean) | `23` |
| [`QEDCore.Principles.ThermodynamicsAndNetworks`](theorems/QEDCore/Principles/ThermodynamicsAndNetworks.lean) | `8` |
| [`QEDCore.Algebra.BandCurvature`](theorems/QEDCore/Algebra/BandCurvature.lean) | `2` |
| [`QEDCore.Algebra.EllipticCurveECDSA`](theorems/QEDCore/Algebra/EllipticCurveECDSA.lean) | `10` |
| [`QEDCore.Algebra.FlagParity`](theorems/QEDCore/Algebra/FlagParity.lean) | `1` |
| [`QEDCore.Algebra.MomentBalance`](theorems/QEDCore/Algebra/MomentBalance.lean) | `2` |
| [`QEDCore.Algebra.PlaneRigidity`](theorems/QEDCore/Algebra/PlaneRigidity.lean) | `1` |
| [`QEDCore.Algebra.RadialOverlap`](theorems/QEDCore/Algebra/RadialOverlap.lean) | `2` |
| [`QEDCore.Algebra.SharedScale`](theorems/QEDCore/Algebra/SharedScale.lean) | `1` |
| [`QEDCore.Algebra.SparseCubic`](theorems/QEDCore/Algebra/SparseCubic.lean) | `3` |
| [`QEDCore.Algebra.WindowScale`](theorems/QEDCore/Algebra/WindowScale.lean) | `1` |
| [`QEDCore.Analysis.AddressPulse`](theorems/QEDCore/Analysis/AddressPulse.lean) | `2` |
| [`QEDCore.Analysis.AffineWalk`](theorems/QEDCore/Analysis/AffineWalk.lean) | `1` |
| [`QEDCore.Analysis.BellCertificate`](theorems/QEDCore/Analysis/BellCertificate.lean) | `4` |
| [`QEDCore.Analysis.BellDynamics`](theorems/QEDCore/Analysis/BellDynamics.lean) | `13` |
| [`QEDCore.Analysis.BellFidelity`](theorems/QEDCore/Analysis/BellFidelity.lean) | `1` |
| [`QEDCore.Analysis.BellMaximum`](theorems/QEDCore/Analysis/BellMaximum.lean) | `11` |
| [`QEDCore.Analysis.BellScalar`](theorems/QEDCore/Analysis/BellScalar.lean) | `2` |
| [`QEDCore.Analysis.BoundaryKernel`](theorems/QEDCore/Analysis/BoundaryKernel.lean) | `1` |
| [`QEDCore.Analysis.ClockDiamond`](theorems/QEDCore/Analysis/ClockDiamond.lean) | `2` |
| [`QEDCore.Analysis.CoherentRead`](theorems/QEDCore/Analysis/CoherentRead.lean) | `2` |
| [`QEDCore.Analysis.CommonScale`](theorems/QEDCore/Analysis/CommonScale.lean) | `1` |
| [`QEDCore.Analysis.CorrelationRepair`](theorems/QEDCore/Analysis/CorrelationRepair.lean) | `1` |
| [`QEDCore.Analysis.CovarianceBox`](theorems/QEDCore/Analysis/CovarianceBox.lean) | `2` |
| [`QEDCore.Analysis.DecayCut`](theorems/QEDCore/Analysis/DecayCut.lean) | `1` |
| [`QEDCore.Analysis.DifferenceObstruction`](theorems/QEDCore/Analysis/DifferenceObstruction.lean) | `2` |
| [`QEDCore.Analysis.EntropyCompression`](theorems/QEDCore/Analysis/EntropyCompression.lean) | `1` |
| [`QEDCore.Analysis.EntropyFlux`](theorems/QEDCore/Analysis/EntropyFlux.lean) | `1` |
| [`QEDCore.Analysis.EntropyMarginal`](theorems/QEDCore/Analysis/EntropyMarginal.lean) | `2` |
| [`QEDCore.Analysis.EntropyQubit`](theorems/QEDCore/Analysis/EntropyQubit.lean) | `3` |
| [`QEDCore.Analysis.FaultDeletion`](theorems/QEDCore/Analysis/FaultDeletion.lean) | `1` |
| [`QEDCore.Analysis.FaultRadius`](theorems/QEDCore/Analysis/FaultRadius.lean) | `1` |
| [`QEDCore.Analysis.FiniteTransport`](theorems/QEDCore/Analysis/FiniteTransport.lean) | `1` |
| [`QEDCore.Analysis.GaussianContrast`](theorems/QEDCore/Analysis/GaussianContrast.lean) | `1` |
| [`QEDCore.Analysis.HingeBounds`](theorems/QEDCore/Analysis/HingeBounds.lean) | `1` |
| [`QEDCore.Analysis.IsotopeCalibration`](theorems/QEDCore/Analysis/IsotopeCalibration.lean) | `3` |
| [`QEDCore.Analysis.IsotopeCut`](theorems/QEDCore/Analysis/IsotopeCut.lean) | `1` |
| [`QEDCore.Analysis.IsotopeDrift`](theorems/QEDCore/Analysis/IsotopeDrift.lean) | `1` |
| [`QEDCore.Analysis.IsotopeMoment`](theorems/QEDCore/Analysis/IsotopeMoment.lean) | `1` |
| [`QEDCore.Analysis.IsotopeResponse`](theorems/QEDCore/Analysis/IsotopeResponse.lean) | `1` |
| [`QEDCore.Analysis.LindbladCongruence`](theorems/QEDCore/Analysis/LindbladCongruence.lean) | `1` |
| [`QEDCore.Analysis.LowExcitation`](theorems/QEDCore/Analysis/LowExcitation.lean) | `2` |
| [`QEDCore.Analysis.MirrorMass`](theorems/QEDCore/Analysis/MirrorMass.lean) | `2` |
| [`QEDCore.Analysis.NetworkPolarization`](theorems/QEDCore/Analysis/NetworkPolarization.lean) | `2` |
| [`QEDCore.Analysis.ObservableCertificate`](theorems/QEDCore/Analysis/ObservableCertificate.lean) | `1` |
| [`QEDCore.Analysis.PassiveClock`](theorems/QEDCore/Analysis/PassiveClock.lean) | `3` |
| [`QEDCore.Analysis.PolarizationStability`](theorems/QEDCore/Analysis/PolarizationStability.lean) | `3` |
| [`QEDCore.Analysis.PredictionOverlap`](theorems/QEDCore/Analysis/PredictionOverlap.lean) | `2` |
| [`QEDCore.Analysis.ProductBudget`](theorems/QEDCore/Analysis/ProductBudget.lean) | `1` |
| [`QEDCore.Analysis.RapidityMixture`](theorems/QEDCore/Analysis/RapidityMixture.lean) | `3` |
| [`QEDCore.Analysis.RatioMixture`](theorems/QEDCore/Analysis/RatioMixture.lean) | `4` |
| [`QEDCore.Analysis.RatioOverlap`](theorems/QEDCore/Analysis/RatioOverlap.lean) | `2` |
| [`QEDCore.Analysis.RatioPowers`](theorems/QEDCore/Analysis/RatioPowers.lean) | `1` |
| [`QEDCore.Analysis.ReadSparsity`](theorems/QEDCore/Analysis/ReadSparsity.lean) | `3` |
| [`QEDCore.Analysis.RectangleCurve`](theorems/QEDCore/Analysis/RectangleCurve.lean) | `2` |
| [`QEDCore.Analysis.RectangleRepair`](theorems/QEDCore/Analysis/RectangleRepair.lean) | `2` |
| [`QEDCore.Analysis.RepeatDesign`](theorems/QEDCore/Analysis/RepeatDesign.lean) | `1` |
| [`QEDCore.Analysis.RepeatedPhase`](theorems/QEDCore/Analysis/RepeatedPhase.lean) | `4` |
| [`QEDCore.Analysis.ResidualPrice`](theorems/QEDCore/Analysis/ResidualPrice.lean) | `1` |
| [`QEDCore.Analysis.RydbergOrder`](theorems/QEDCore/Analysis/RydbergOrder.lean) | `1` |
| [`QEDCore.Analysis.SharedCalibration`](theorems/QEDCore/Analysis/SharedCalibration.lean) | `1` |
| [`QEDCore.Analysis.SignTwirling`](theorems/QEDCore/Analysis/SignTwirling.lean) | `2` |
| [`QEDCore.Analysis.SignedEnvelope`](theorems/QEDCore/Analysis/SignedEnvelope.lean) | `1` |
| [`QEDCore.Analysis.SparseWalsh`](theorems/QEDCore/Analysis/SparseWalsh.lean) | `1` |
| [`QEDCore.Analysis.SpectralPath`](theorems/QEDCore/Analysis/SpectralPath.lean) | `1` |
| [`QEDCore.Analysis.SpinBalance`](theorems/QEDCore/Analysis/SpinBalance.lean) | `2` |
| [`QEDCore.Analysis.SquaredSelector`](theorems/QEDCore/Analysis/SquaredSelector.lean) | `2` |
| [`QEDCore.Analysis.TiltedTest`](theorems/QEDCore/Analysis/TiltedTest.lean) | `2` |
| [`QEDCore.Analysis.TriangleBalance`](theorems/QEDCore/Analysis/TriangleBalance.lean) | `5` |
| [`QEDCore.Analysis.TriangleCount`](theorems/QEDCore/Analysis/TriangleCount.lean) | `4` |
| [`QEDCore.Analysis.TriangleDegree`](theorems/QEDCore/Analysis/TriangleDegree.lean) | `5` |
| [`QEDCore.Analysis.TriangleFinite`](theorems/QEDCore/Analysis/TriangleFinite.lean) | `6` |
| [`QEDCore.Analysis.TriangleIsolation`](theorems/QEDCore/Analysis/TriangleIsolation.lean) | `1` |
| [`QEDCore.Analysis.TriangleLabels`](theorems/QEDCore/Analysis/TriangleLabels.lean) | `10` |
| [`QEDCore.Analysis.TriangleLadder`](theorems/QEDCore/Analysis/TriangleLadder.lean) | `6` |
| [`QEDCore.Analysis.TriangleOperator`](theorems/QEDCore/Analysis/TriangleOperator.lean) | `5` |
| [`QEDCore.Analysis.TrianglePorts`](theorems/QEDCore/Analysis/TrianglePorts.lean) | `1` |
| [`QEDCore.Analysis.TriangleReservoir`](theorems/QEDCore/Analysis/TriangleReservoir.lean) | `3` |
| [`QEDCore.Analysis.TriangleSites`](theorems/QEDCore/Analysis/TriangleSites.lean) | `5` |
| [`QEDCore.Analysis.TriangleStep`](theorems/QEDCore/Analysis/TriangleStep.lean) | `3` |
| [`QEDCore.Analysis.TriangleSum`](theorems/QEDCore/Analysis/TriangleSum.lean) | `5` |
| [`QEDCore.Canon.MathlibCanon`](theorems/QEDCore/Canon/MathlibCanon.lean) | `0` |
| [`QEDCore.DynamicalSystems.ChebIntGram`](theorems/QEDCore/DynamicalSystems/ChebIntGram.lean) | `60` |
| [`QEDCore.DynamicalSystems.CoolingSweep`](theorems/QEDCore/DynamicalSystems/CoolingSweep.lean) | `1` |
| [`QEDCore.DynamicalSystems.LorenzCert01`](theorems/QEDCore/DynamicalSystems/LorenzCert01.lean) | `1` |
| [`QEDCore.DynamicalSystems.LorenzCert02`](theorems/QEDCore/DynamicalSystems/LorenzCert02.lean) | `1` |
| [`QEDCore.DynamicalSystems.LorenzCert03`](theorems/QEDCore/DynamicalSystems/LorenzCert03.lean) | `1` |
| [`QEDCore.DynamicalSystems.LorenzCert04`](theorems/QEDCore/DynamicalSystems/LorenzCert04.lean) | `1` |
| [`QEDCore.DynamicalSystems.LorenzGradientLike`](theorems/QEDCore/DynamicalSystems/LorenzGradientLike.lean) | `11` |
| [`QEDCore.DynamicalSystems.LorenzHybridReduction`](theorems/QEDCore/DynamicalSystems/LorenzHybridReduction.lean) | `14` |
| [`QEDCore.DynamicalSystems.LorenzIntervalCert`](theorems/QEDCore/DynamicalSystems/LorenzIntervalCert.lean) | `17` |
| [`QEDCore.DynamicalSystems.LorenzMainTheorems`](theorems/QEDCore/DynamicalSystems/LorenzMainTheorems.lean) | `2` |
| [`QEDCore.Optimization.AlternatingPDHG`](theorems/QEDCore/Optimization/AlternatingPDHG.lean) | `19` |
| [`QEDCore.Optimization.BinaryMixture`](theorems/QEDCore/Optimization/BinaryMixture.lean) | `3` |
| [`QEDCore.Optimization.CappedReversal`](theorems/QEDCore/Optimization/CappedReversal.lean) | `1` |
| [`QEDCore.Optimization.PhaseRank`](theorems/QEDCore/Optimization/PhaseRank.lean) | `4` |
| [`QEDCore.Thermodynamics.ThermoelectricBounds`](theorems/QEDCore/Thermodynamics/ThermoelectricBounds.lean) | `24` |

## Published Papers (`papers/`)

| ID | Publication | Domain | Links |
| :---: | :--- | :--- | :--- |
| **QED-24** | [Hardware-Aware SIMD and GPU Warp Sorting Networks via Exact 0-1 Inversion-Matrix Search, Zero-Shuffle Odd-Even Reduction, and SAT-Verified CEGAR](papers/simd-sorting-networks/) | Computer Science & Systems | [PDF](papers/simd-sorting-networks/manuscript.pdf) · [QEDCore Page](https://qedcore.com/papers/simd-sorting-networks/) |
| **QED-23** | [Machine-Learned Stability and First-Principles Metastability in Hole-Doped Layered Borocarbides](papers/na2mgb6c6-borocarbide/) | Condensed Matter | [PDF](papers/na2mgb6c6-borocarbide/manuscript.pdf) · [QEDCore Page](https://qedcore.com/papers/na2mgb6c6-borocarbide/) |
| **QED-15** | [Certifying the Universal Non-i.i.d. Berry-Esseen Constant Strictly Below 0.544 via Trigonometric Supporting-Hyperplane Duality](papers/noniid-berry-esseen/) | Probability & Statistics | [PDF](papers/noniid-berry-esseen/manuscript.pdf) · [QEDCore Page](https://qedcore.com/papers/noniid-berry-esseen/) |
| **QED-13** | [Global Convergence in the Lorenz System for 0 <= rho <= 13.922](papers/lorenz-global-convergence/) | Dynamical Systems | [PDF](papers/lorenz-global-convergence/manuscript.pdf) · [QEDCore Page](https://qedcore.com/papers/lorenz-global-convergence/) |
| **QED-06** | [Exact Second-Order Asymptotics and Non-Asymptotic O(1/x^2) Gaussian Tail Bounds for Weighted Rademacher Sums](papers/rademacher-sharp-asymptotics/) | Probability & Statistics | [PDF](papers/rademacher-sharp-asymptotics/manuscript.pdf) · [QEDCore Page](https://qedcore.com/papers/rademacher-sharp-asymptotics/) |
| **QED-04A** | [Global Stability of Nine-Mode Shear Flow for All Reynolds Numbers up to 75 via Exponential-Energy Lifting](papers/mfe9-global-stability/) | Fluid Dynamics | [PDF](papers/mfe9-global-stability/manuscript.pdf) · [QEDCore Page](https://qedcore.com/papers/mfe9-global-stability/) |
| **QED-09** | [Certified Constant-Factor Improvements over Silver Gradient Schedules Using Time-Varying Heavy-Ball](papers/heavy-ball-acceleration/) | Optimization | [PDF](papers/heavy-ball-acceleration/manuscript.pdf) · [QEDCore Page](https://qedcore.com/papers/heavy-ball-acceleration/) |
| **QED-17** | [An Omega-tilde(T^(-4/3)) Last-Iterate Lower Bound for Heavy-Ball with Predetermined Bounded Momentum](papers/heavy-ball-lower-bound/) | Optimization | [PDF](papers/heavy-ball-lower-bound/manuscript.pdf) · [QEDCore Page](https://qedcore.com/papers/heavy-ball-lower-bound/) |

## Open-Source Collaboration

We welcome external mathematicians, scientists, formalizers, and reviewers to:
- **Build & reuse** any module in `theorems/` directly against standard Mathlib.
- **Contribute new Lean 4 modules or verifications** under `community/` (or open PRs anywhere) — see [`CONTRIBUTING.md`](CONTRIBUTING.md).
- **Reproduce & audit** any paper's proofs or benchmarks in `papers/<slug>/supplemental/`.

## Maintainer, Authorship & AI Disclosure

- **Andrew Barisser** — QEDCore ([`qedcore.com`](https://qedcore.com))
- **ORCID:** [`0009-0000-5614-7894`](https://orcid.org/0009-0000-5614-7894)
- **Email:** `barisser@alum.mit.edu`
- **Repository:** [`https://github.com/barisser/qedcore`](https://github.com/barisser/qedcore)

AI (Google DeepMind's Gemini models) plays a primary role in mathematical exploration, proof construction, and formalization under human research direction, while every theorem is independently machine-checked by the Lean 4 kernel with zero `sorry` and zero `native_decide`.
