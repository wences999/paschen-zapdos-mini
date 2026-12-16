# PD20 CAMPAIGN INPUT (Glow-Zapdos v0.2.0 experimental; campaign PD20, argon1d_project/01_campaigns/pd20_*), derived
# from circuit1d_argon20_kinksync.i (FU-C05A-KINK; itself the ARGON20 input + t1 sync) with ONLY these changes:
#   * source waveform: U(t) is a PiecewiseLinear staircase given per case by the node lists src_t (s) and src_U (V);
#     the negative terminal uses the same nodes with src_Uneg = -src_U (exactly -U). Every waveform node is also an
#     output sync time (Outputs/profiles/sync_times = src_t), so each slope change is an accepted-step boundary
#     (MOOSE TimeStepper::constrainStep, timestep_tolerance 1e-12 s). No breakdown voltage or reference voltage is
#     passed to the solver: the nodes only describe the applied source.
#   * background switch-off time t_bg_off and end time t_end are explicit case inputs;
#   * removed: r1, r2, U_low, U_cap, t_hold, t_bg_on_hold, t_bg_off_override, branch_t0, branch_U and the derived
#     U_1, t1, t2, profile_times_list (no longer used; MOOSE rejects unused variables);
#   * electrode area and the limiter current floor are case inputs (area = pi (0.03 m)^2 in PD20; I_floor_A =
#     1e-3 C0 (1e7 V/s) with C0 = eps0 A / L, same definition as before).
#   * v2 (2026-10-23 01:10, after the stopped stage-P pilots): the I limiter tracks the variable I_limit_pp
#     (default I_out_cathode_A = unchanged behaviour). PD20 passes I_limit_pp = I_out_cathode_cond_A (cathode
#     conduction current) and I_floor_A = 1e-6 A: with A = pi (0.03 m)^2 the circuit RC time (253 ns) exceeds
#     dt_max (100 ns), and limiting on the total current made every source transition cost ~1000+ steps
#     (dt ~ eps RC); conduction-current and N_e growth remain limited.
#   * v3 (2026-10-23, after the stopped stage-P2 pilots): output only. FlushedCSV journal_only = true (patch 0006),
#     console postprocessor table off, and an extra Exodus output 'xt' every 200 steps (no sync times).
# Physics, data, BCs, circuit topology, solver settings and guards are unchanged.
#
# ARGON20 CAMPAIGN INPUT (campaign copy, created 2026-10-21; campaign argon20, argon1d_project/01_campaigns): copy of
# DC_GLOW_paschen/inputs/circuit1d_vc3.i (unchanged; frozen in release argon1d v0.1.0) with only these changes:
#   * source waveform: U = r1 t up to U_1 = min(U_low, U_cap) (r1 = 2.5e6 V/s), then U_1 + r2 (t - t1) up to U_cap
#     (r2 = 2.5e5 V/s), then U_cap held for t_hold = 4e-4 s; background on during the first t_bg_on_hold = 2e-4 s of
#     the hold, then the same tanh switch-off (tau_bg_off = 1e-6 s). Only the external source is driven (no electrode
#     Dirichlet condition). FIXED_SOURCE_HOLD branches: U = branch_U for t >= branch_t0 (checkpoint time), with
#     t_bg_off_override and t_stop set by the branch definition;
#   * extra postprocessors: linear iterations, species current densities at mid-gap, background strength;
#   * extra profile fields: transport coefficients (mu, D of e and Ar+), electron E/N [Td];
#   * model-validity guards (Terminator, graceful stop, no clipping): electron mean energy above the BOLSIG+ table
#     maximum 133.986 eV, or ion E/N above the 1e5 Td table maximum;
#   * checkpoints every 10 accepted steps (<= 1 us at dt_max = 1e-7 s), all kept.
#   * static profile times extended to 0 ... 1.6e-3 s (every 5e-6 s) to cover the longest scan and the branches.
# Physics, data, BCs, circuit and solver settings are those of circuit1d_vc3.i.
#
# VC3 CONSOLIDATION VARIANT (2026-10-20 15:45, campaign VC3): copy of circuit1d_vc2.i (unchanged) with only:
#   * restart-safe profile output: the Exodus 'profiles' output uses the STATIC parameter sync_times (list in
#     profile_times_list) instead of a Times object. Reason (MOOSE Output::onInterval): the restartable time list of a
#     sync_times_object is compared with the list captured at construction and the run aborts if they differ (VC2
#     A8e/A8f, where the continuation changed the end time); the Times block of circuit1d_vc2.i is removed;
#   * every AuxKernel also executes on 'initial', so the t = 0 postprocessor row holds the true initial populations;
#   * optional time-step limiter (inactive by default, dt_rel_change = 1e30): IterationAdaptiveDT is additionally
#     limited by dt_lim = dt_rel_change * max(X, X_floor) / |dX/dt| (previous step) for X = N_e_per_area (floor
#     N_floor_m2) and X = total circuit current (floor I_floor_A): the relative change per step of the electron
#     population and of the current is limited to ~dt_rel_change.
# With the limiter inactive, physics, circuit, data, BCs and solver settings are identical to circuit1d_vc2.i.
#
# VERIFICATION CAMPAIGN VC2 (created 2026-10-20 08:40, unattended campaign of 2026-10-20): copy of
# circuit1d_ignition.i (unchanged, kept as the pilot input) with only these differences:
#   * time derivatives: ConservativeLogTimeDerivative (patch 0004) on em, Arp, mean_en by default (the pilot
#     selected it on the command line from CT-1 on);
#   * scalar output: FlushedCSV (patch 0005), 17 significant digits, journal file <base>_csv_journal.csv
#     flushed after every output row (L35); the standard CSV is still written, also at 17 digits;
#   * wall_guard: Terminator that ends the run gracefully (normal final output) once the solver wall time
#     t_wall exceeds wall_soft_s (default: never); the supervisor's hard wall limit is a backstop only;
#   * residual-norm printing off (log size); checkpoints every 500 steps (4 kept);
#   * every postprocessor also executes on 'initial', so the t = 0 row holds the initial state (pilot: zeros).
# Physics, circuit, data, BCs and solver settings are identical to the pilot input.
#
# CIRCUIT-COUPLED IGNITION CAMPAIGN (created 2026-10-19, campaign "circuit ignition 1D"): 1D argon DC
# discharge driven by a DC supply through a ballast resistor Rb and a current-sensing shunt Rs.
# Plasma model, transport data and species boundary conditions are those of becker1d_benchmark.i; the
# fixed-electrode-potential baseline inputs are NOT modified. Documentation: DC_GLOW_paschen/docs/circuit_ignition.md
#
# CIRCUIT (all potentials physical, relative to ground; no internal gauge shift):
#   ground = supply (+) --- Rs --- anode (x = L) --- argon gap --- cathode (x = 0) --- Rb --- supply (-) at -U(t)
#   I > 0: conventional current from the anode through the gas to the cathode.
#   phi_anode   = -I_s Rs          (I_s: current through Rs = current entering the gas at the anode)
#   phi_cathode = -U(t) + I_b Rb   (I_b: current through Rb = current leaving the gas at the cathode)
#   V_gap = phi_anode - phi_cathode;  U = I_b Rb + V_gap + I_s Rs  (I_b = I_s in the continuum)
# IMPLEMENTATION (revised 2026-10-20 00:23, previous version in inputs/backup/): one
# CircuitPenaltyTotalCurrentBC per electrode, BOTH driven by the cathode ElectrodeTotalCurrentUserObject
# I = I_out(cathode) (conduction + displacement, > 0 leaving the plasma at x = 0), because Rb and Rs are in
# one series loop and carry the same current (I_b = I_s = I). Cathode: surface = cathode, phi_c = -U + I Rb.
# Anode: surface = anode, phi_a = 0 - I Rs. A second user object at the anode (I_anode_uo) is evaluated as a
# diagnostic only: its wall FE-gradient flux was 16 % low at steady state (L04, run R-20261020-001327-f1fc).
# Note (L34): `surface = anode` is correct here ONLY because the current comes from the CATHODE user object;
# with an anode user object (I_out(anode) = -I) it would give phi_a = +I Rs (test VC-1b).
#
# PILOT ASSUMPTIONS (not measurements): electrode area 1e-4 m^2; Rb = 1e5 ohm; Rs = 1e3 ohm.
# SOURCE: U(t) = ramp_rate * t up to U_max, then constant U_max (hold). U_max is a tested operating limit.
# SEED: uniform charge-neutral n_e = n_Ar+ = n_seed, mean energy eps_seed.
# BACKGROUND IONIZATION (optional, S_bg >= 0): uniform pair source S_bg (m^-3 s^-1) with electron energy
# eps_bg, switched off smoothly at t_bg_off (width tau_bg_off) to test self-sustainment.
# SI units; densities are ln(mol m^-3) inside the solver; Zapdos constants (e = 1.6e-19, N_A = 6.02e23,
# eps0 = 8.85e-12, k_B = 1.38e-23).

# ---- case parameters (overridden on the command line by the campaign driver) ----
L = 0.01                 # m, electrode gap
nx = 400
p_gas = 66.6612          # Pa (authoritative case input)
T_gas = 273.0            # K
gamma = 0.06
se_energy = 5.0          # eV, mean energy of secondary electrons
area = 1.0e-4            # m^2, pilot electrode area (assumption)
Rb = 1.0e5               # ohm, ballast resistor (between cathode and supply negative terminal)
Rs = 1.0e3               # ohm, shunt resistor (between ground and anode)
penalty = 1.0e-3         # F/m^2 (1D), numerical penalty coefficient of the circuit condition; NOT a resistance
n_seed = 1.0e10          # m^-3, initial uniform seed n_e = n_Ar+
eps_seed = 4.0           # eV, initial electron mean energy
S_bg = 1.0e9             # m^-3 s^-1, background pair-production rate (0 disables)
eps_bg = 4.0             # eV, mean energy of background electrons
tau_bg_off = 1.0e-6      # s, switch-off width (tanh)
dt_max = 1.0e-7          # s, time-step limit
# prof_dt removed in VC3 (profile times come from the static profile_times_list; MOOSE rejects unused variables)
t_stop = 1.0             # s, optional earlier stop for shortened convergence runs (default: no effect)
wall_soft_s = 1.0e9      # s, solver wall time after which wall_guard ends the run gracefully (VC2)
dt_rel_change = 1.0e30   # 1, limiter: max relative change per step of N_e and I (1e30 = inactive)
N_floor_m2 = 1.0         # m^-2, limiter floor for N_e per area (1e-4 expected electrons in A = 1e-4 m^2)
I_floor_A = 8.85e-10     # A, limiter floor for |I| of the tracked current (PD20 sets it per case)
I_limit_pp = I_out_cathode_A   # current tracked by the I limiter (PD20 v2: I_out_cathode_cond_A, see header)
# ---- waveform (PD20) ----
src_t = '0 1e-4'            # s, waveform node times (per case; strictly increasing); also output sync times
src_U = '0 100'             # V, source magnitude at the nodes (per case)
src_Uneg = '0 -100'         # V, = -src_U (negative-terminal potential at the nodes)
t_bg_off = 1.0              # s, background tanh switch-off time (per case)
t_end = 1.0e-4              # s, scheduled end of the case waveform
end_time = ${fparse min(t_end, t_stop)}   # s
# ---- derived ----
N_gas = ${fparse p_gas / (1.38e-23 * T_gas)}          # m^-3 (Zapdos k_B for consistency)
ln_c_gas = ${fparse log(N_gas / 6.02e23)}             # ln(mol m^-3)
ln_c_seed = ${fparse log(n_seed / 6.02e23)}
data_root = 'SET_BY_LAUNCHER'   # repository data/ directory; dcglow.launcher passes data_root=<repo>/data
ion_table = '${data_root}/transport/processed/Arp_in_Ar_K0_composite_v1/zapdos/reduced_mobility_KN.txt'
tables = '${data_root}/transport/processed/Ar_Phelps_BOLSIGplus_T273_temporal/zapdos'

[GlobalParams]
  potential_units = V
  use_moles = true
[]

[Mesh]
  [gen]
    type = GeneratedMeshGenerator
    dim = 1
    xmin = 0
    xmax = ${L}
    nx = ${nx}
  []
[]

[Functions]
  [U_source]          # V, source magnitude U(t) >= 0 (staircase nodes; constant after the last node)
    type = PiecewiseLinear
    x = ${src_t}
    y = ${src_U}
  []
  [V_negative_terminal]   # V, potential of the supply negative terminal = -U(t) (same nodes)
    type = PiecewiseLinear
    x = ${src_t}
    y = ${src_Uneg}
  []
  [V_ground]          # V, supply positive terminal (ground)
    type = ConstantFunction
    value = 0
  []
  [bg_switch]         # 1 before t_bg_off, 0 after (smooth)
    type = ParsedFunction
    expression = '0.5 * (1 - tanh((t - ${t_bg_off}) / ${tau_bg_off}))'
  []
[]

[Variables]
  [em]
    initial_condition = ${ln_c_seed}
  []
  [Arp]
    initial_condition = ${ln_c_seed}
  []
  [mean_en]
    initial_condition = ${fparse ln_c_seed + log(eps_seed)}
  []
  [potential]
    initial_condition = 0   # U(0) = 0
  []
[]

[AuxVariables]
  [mu_e_aux]          # m^2/(V s), electron mobility (material property muem)
    order = CONSTANT
    family = MONOMIAL
  []
  [D_e_aux]           # m^2/s, electron diffusivity (diffem)
    order = CONSTANT
    family = MONOMIAL
  []
  [mu_i_aux]          # m^2/(V s), Ar+ mobility (muArp)
    order = CONSTANT
    family = MONOMIAL
  []
  [D_i_aux]           # m^2/s, Ar+ diffusivity (diffArp)
    order = CONSTANT
    family = MONOMIAL
  []
  [EoverN_e_Td]       # Td, |E| / N_gas (electron reduced field; tables are indexed by mean energy, LMEA)
    order = CONSTANT
    family = MONOMIAL
  []
  [Ar]
    initial_condition = ${ln_c_gas}
  []
  [n_e]
    order = CONSTANT
    family = MONOMIAL
  []
  [n_Arp]
    order = CONSTANT
    family = MONOMIAL
  []
  [mean_energy_eV]    # eV, electron mean energy exp(mean_en - em)
    order = CONSTANT
    family = MONOMIAL
  []
  [Efield]            # V/m, x component
    order = CONSTANT
    family = MONOMIAL
  []
  [j_em]              # A/m^2, electron conduction current density (FE gradients, element value)
    order = CONSTANT
    family = MONOMIAL
  []
  [j_Arp]
    order = CONSTANT
    family = MONOMIAL
  []
  [j_total]           # A/m^2, conduction current density (x component; I > 0 convention means j_x < 0)
    order = CONSTANT
    family = MONOMIAL
  []
  [EoverN_ion_Td]
    order = CONSTANT
    family = MONOMIAL
  []
  [S_iz]              # m^-3 s^-1, ionization rate
    order = CONSTANT
    family = MONOMIAL
  []
  [rho_net]           # C/m^3, net space charge e (n_i - n_e)
    order = CONSTANT
    family = MONOMIAL
  []
  # residual contributions of the species BCs (save_in, nodal): BC-imposed wall fluxes, limitation L04
  [r_em_kinetic]
  []
  [r_em_see]
  []
  [r_Arp_drift]
  []
[]

[Kernels]
  [em_dt]
    type = ConservativeLogTimeDerivative   # patch 0004 (L30)
    variable = em
  []
  [em_adv]
    type = EFieldAdvection
    variable = em
    position_units = 1
  []
  [em_diff]
    type = CoeffDiffusion
    variable = em
    position_units = 1
  []
  [em_iz]
    type = EEDFReactionLog
    variable = em
    electrons = em
    target = Ar
    mean_energy = mean_en
    reaction = 'em + Ar -> em + em + Ar+'
    coefficient = 1
  []
  [em_bg]             # background pair source, mol m^-3 s^-1
    type = BodyForce
    variable = em
    value = ${fparse S_bg / 6.02e23}
    function = bg_switch
  []
  [Arp_dt]
    type = ConservativeLogTimeDerivative   # patch 0004 (L30)
    variable = Arp
  []
  [Arp_adv]
    type = EFieldAdvection
    variable = Arp
    position_units = 1
  []
  [Arp_diff]
    type = CoeffDiffusion
    variable = Arp
    position_units = 1
  []
  [Arp_iz]
    type = EEDFReactionLog
    variable = Arp
    electrons = em
    target = Ar
    mean_energy = mean_en
    reaction = 'em + Ar -> em + em + Ar+'
    coefficient = 1
  []
  [Arp_bg]
    type = BodyForce
    variable = Arp
    value = ${fparse S_bg / 6.02e23}
    function = bg_switch
  []
  [poisson]
    type = CoeffDiffusionLin
    variable = potential
    position_units = 1
  []
  [rho_Arp]
    type = ChargeSourceMoles_KV
    variable = potential
    charged = Arp
  []
  [rho_em]
    type = ChargeSourceMoles_KV
    variable = potential
    charged = em
  []
  [en_dt]
    type = ConservativeLogTimeDerivative   # patch 0004 (L30)
    variable = mean_en
  []
  [en_adv]
    type = EFieldAdvection
    variable = mean_en
    position_units = 1
  []
  [en_diff]
    type = CoeffDiffusion
    variable = mean_en
    position_units = 1
  []
  [en_joule]
    type = JouleHeating
    variable = mean_en
    electrons = em
    position_units = 1
  []
  [en_iz_loss]
    type = EEDFEnergyLog
    variable = mean_en
    electrons = em
    target = Ar
    reaction = 'em + Ar -> em + em + Ar+'
    threshold_energy = -15.8
  []
  [en_ex_loss]
    type = EEDFEnergyLog
    variable = mean_en
    electrons = em
    target = Ar
    reaction = 'em + Ar -> em + Ar*'
    threshold_energy = -11.5
  []
  [en_el_loss]
    type = EEDFElasticLog
    variable = mean_en
    electrons = em
    target = Ar
    reaction = 'em + Ar -> em + Ar'
  []
  [en_bg]             # energy carried by background electrons, mol eV m^-3 s^-1
    type = BodyForce
    variable = mean_en
    value = ${fparse S_bg * eps_bg / 6.02e23}
    function = bg_switch
  []
[]

[AuxKernels]
  [mu_e_aux]
    type = ADMaterialRealAux
    variable = mu_e_aux
    property = muem
    execute_on = 'initial timestep_end'
  []
  [D_e_aux]
    type = ADMaterialRealAux
    variable = D_e_aux
    property = diffem
    execute_on = 'initial timestep_end'
  []
  [mu_i_aux]
    type = ADMaterialRealAux
    variable = mu_i_aux
    property = muArp
    execute_on = 'initial timestep_end'
  []
  [D_i_aux]
    type = ADMaterialRealAux
    variable = D_i_aux
    property = diffArp
    execute_on = 'initial timestep_end'
  []
  [EoverN_e_Td]
    type = ParsedAux
    variable = EoverN_e_Td
    coupled_variables = 'Efield'
    expression = 'abs(Efield) / ${N_gas} * 1e21'
    execute_on = 'initial timestep_end'
  []
  [n_e]
    type = DensityMoles
    execute_on = 'initial linear timestep_end'
    variable = n_e
    density = em
  []
  [n_Arp]
    type = DensityMoles
    execute_on = 'initial linear timestep_end'
    variable = n_Arp
    density = Arp
  []
  [mean_energy_eV]
    type = ParsedAux
    execute_on = 'initial linear timestep_end'
    variable = mean_energy_eV
    coupled_variables = 'mean_en em'
    expression = 'exp(mean_en - em)'
  []
  [Efield]
    type = Efield
    execute_on = 'initial linear timestep_end'
    component = 0
    variable = Efield
    position_units = 1
  []
  [j_em]
    type = ADCurrent
    execute_on = 'initial linear timestep_end'
    density = em
    variable = j_em
    art_diff = false
    position_units = 1
  []
  [j_Arp]
    type = ADCurrent
    execute_on = 'initial linear timestep_end'
    density = Arp
    variable = j_Arp
    art_diff = false
    position_units = 1
  []
  [EoverN_ion_Td]
    type = ADMaterialRealAux
    execute_on = 'initial linear timestep_end'
    variable = EoverN_ion_Td
    property = EoverN_Td_Arp
  []
  [j_total]
    type = ParsedAux
    execute_on = 'initial linear timestep_end'
    variable = j_total
    coupled_variables = 'j_em j_Arp'
    expression = 'j_em + j_Arp'
  []
  [S_iz]
    type = ProcRateForRateCoeff
    execute_on = 'initial linear timestep_end'
    variable = S_iz
    v = em
    w = Ar
    reaction = 'em + Ar -> em + em + Ar+'
  []
  [rho_net]
    type = ParsedAux
    execute_on = 'initial linear timestep_end'
    variable = rho_net
    coupled_variables = 'n_Arp n_e'
    expression = '1.6e-19 * (n_Arp - n_e)'
  []
[]

[Materials]
  [field_solver]
    type = FieldSolverMaterial
    potential = potential
  []
  [permittivity]
    type = ElectrostaticPermittivity
    potential = potential
  []
  [electrons]
    type = ElectronTransportCoefficients
    interp_trans_coeffs = true
    ramp_trans_coeffs = false
    pressure_dependent_electron_coeff = true
    p_gas = ${p_gas}
    T_gas = ${T_gas}
    electrons = em
    electron_energy = mean_en
    property_tables_file = '${tables}/electron_moments.txt'
  []
  [Arp]
    type = ADFieldDependentIonTransport
    heavy_species_name = Arp
    heavy_species_mass = 6.6335e-26
    heavy_species_charge = 1
    reduced_mobility_file = ${ion_table}
    p_gas = ${p_gas}
    T_gas = ${T_gas}
    potential_units = V
  []
  [Ar]
    type = ADHeavySpecies
    heavy_species_name = Ar
    heavy_species_mass = 6.6335e-26
    heavy_species_charge = 0
  []
  [k_el]
    type = ZapdosEEDFRateConstant
    mean_energy = mean_en
    electrons = em
    file_location = '${tables}'
    property_file = 'ar_elastic_effective.txt'
    reaction = 'em + Ar -> em + Ar'
  []
  [k_ex]
    type = ZapdosEEDFRateConstant
    mean_energy = mean_en
    electrons = em
    file_location = '${tables}'
    property_file = 'ar_excitation.txt'
    reaction = 'em + Ar -> em + Ar*'
  []
  [k_iz]
    type = ZapdosEEDFRateConstant
    mean_energy = mean_en
    electrons = em
    file_location = '${tables}'
    property_file = 'ar_ionization.txt'
    reaction = 'em + Ar -> em + em + Ar+'
  []
[]

[UserObjects]
  [guard_eps_table]   # model-validity guard: electron mean energy above the BOLSIG+ table maximum (no clipping)
    type = Terminator
    expression = 'eps_max_eV > 133.986'
    fail_mode = HARD
    error_level = INFO
    message = 'ARGON20 guard: electron mean energy above the transport-table maximum 133.986 eV; run ended gracefully'
    execute_on = timestep_end
  []
  [guard_ion_table]   # model-validity guard: ion E/N above the mobility-table maximum
    type = Terminator
    expression = 'EoverN_Arp_max > 1e5'
    fail_mode = HARD
    error_level = INFO
    message = 'ARGON20 guard: ion E/N above the mobility-table maximum 1e5 Td; run ended gracefully'
    execute_on = timestep_end
  []
  [wall_guard]        # VC2: graceful stop at the soft wall limit (final outputs written, files closed)
    type = Terminator
    expression = 't_wall > ${wall_soft_s}'
    fail_mode = HARD
    error_level = INFO
    message = 'VC2 wall_guard: soft wall-time limit reached, run ended gracefully'
    execute_on = timestep_end
  []
  [I_cathode_uo]      # A, total current leaving the plasma at x = 0 (= +I_b)
    type = ElectrodeTotalCurrentUserObject
    boundary = left
    species = 'em Arp'
    potential = potential
    dependencies = 'mean_en'
    area = ${area}
    include_displacement_current = true
    position_units = 1
    execute_on = 'initial linear nonlinear timestep_end'
  []
  [I_anode_uo]        # A, total current leaving the plasma at x = L (= -I_s)
    type = ElectrodeTotalCurrentUserObject
    boundary = right
    species = 'em Arp'
    potential = potential
    dependencies = 'mean_en'
    area = ${area}
    include_displacement_current = true
    position_units = 1
    execute_on = 'initial linear nonlinear timestep_end'
  []
[]

[BCs]
  [phi_cathode_circuit]   # phi_c = -U(t) + I_b Rb
    type = CircuitPenaltyTotalCurrentBC
    variable = potential
    boundary = left
    current = I_cathode_uo
    source_potential = V_negative_terminal
    surface = cathode
    penalty = ${penalty}
    resistance = ${Rb}
    coupled_variables = 'em Arp mean_en'
  []
  # phi_a = -I Rs. Series loop: Rs carries the same current as Rb, so the cathode user object is used here too.
  # The anode user object (wall FE-gradient flux) was 16 % low at steady state in run R-20261020-001327-f1fc
  # while the BC-imposed fluxes and the mid-gap current agreed (L04); it stays as a diagnostic only.
  # With I = I_out(cathode) the anode relation is phi_a = 0 - I Rs, i.e. resistance = -Rs with surface = cathode
  # (phi = V_s + I_out R); CircuitPenaltyTotalCurrentBC rejects R < 0, so surface = anode is used, which gives
  # phi = V_s - I_out(cathode) Rs = -I Rs: correct here because the current is the CATHODE current (cf. L34).
  [phi_anode_circuit]
    type = CircuitPenaltyTotalCurrentBC
    variable = potential
    boundary = right
    current = I_cathode_uo
    source_potential = V_ground
    surface = anode
    penalty = ${penalty}
    resistance = ${Rs}
    coupled_variables = 'em Arp mean_en'
  []
  [em_kinetic]
    type = SakiyamaElectronDiffusionBC
    variable = em
    electron_energy = mean_en
    boundary = 'left right'
    position_units = 1
    save_in = r_em_kinetic
  []
  [em_see]
    type = SakiyamaSecondaryElectronBC
    variable = em
    ions = Arp
    emission_coeffs = ${gamma}
    boundary = left
    position_units = 1
    save_in = r_em_see
  []
  [Arp_drift]
    type = SakiyamaIonAdvectionBC
    variable = Arp
    boundary = 'left right'
    position_units = 1
    save_in = r_Arp_drift
  []
  [en_kinetic]
    type = SakiyamaEnergyDiffusionBC
    variable = mean_en
    electrons = em
    boundary = 'left right'
    position_units = 1
  []
  [en_see]
    type = SakiyamaEnergySecondaryElectronBC
    variable = mean_en
    electrons = em
    ions = Arp
    secondary_electron_temperature_equal_to_bulk = false
    secondary_electron_energy = ${se_energy}
    emission_coeffs = ${gamma}
    boundary = left
    position_units = 1
  []
[]

[Postprocessors]
  [lin_its]           # linear iterations of the step
    type = NumLinearIterations
    execute_on = 'initial timestep_end'
  []
  [j_em_mid]          # A/m^2, electron conduction current density at mid-gap (x component)
    type = PointValue
    variable = j_em
    point = '${fparse 0.5 * L + 1e-9} 0 0'
    execute_on = 'initial timestep_end'
  []
  [j_Arp_mid]         # A/m^2, ion conduction current density at mid-gap (x component)
    type = PointValue
    variable = j_Arp
    point = '${fparse 0.5 * L + 1e-9} 0 0'
    execute_on = 'initial timestep_end'
  []
  [bg_strength]       # m^-3 s^-1, background pair production rate S_bg * switch(t)
    type = FunctionValuePostprocessor
    function = bg_switch
    scale_factor = ${S_bg}
    execute_on = 'initial timestep_end'
  []
  # --- VC3 time-step limiter (inactive unless dt_rel_change < 1e30)
  [rate_Ne_abs]       # m^-2 s^-1, |N_e^n - N_e^(n-1)| / dt_n
    type = ChangeOverTimePostprocessor
    postprocessor = N_e_per_area
    take_absolute_value = true
    divide_by_dt = true
    execute_on = 'initial timestep_end'
  []
  [rate_I_abs]        # A/s, |I^n - I^(n-1)| / dt_n, total circuit current
    type = ChangeOverTimePostprocessor
    postprocessor = ${I_limit_pp}
    take_absolute_value = true
    divide_by_dt = true
    execute_on = 'initial timestep_end'
  []
  [dt_lim_Ne]         # s
    type = ParsedPostprocessor
    pp_names = 'N_e_per_area rate_Ne_abs'
    pp_symbols = 'N r'
    expression = '${dt_rel_change} * max(abs(N), ${N_floor_m2}) / max(r, 1e-300)'
    execute_on = 'initial timestep_end'
  []
  [dt_lim_I]          # s
    type = ParsedPostprocessor
    pp_names = '${I_limit_pp} rate_I_abs'
    pp_symbols = 'I r'
    expression = '${dt_rel_change} * max(abs(I), ${I_floor_A}) / max(r, 1e-300)'
    execute_on = 'initial timestep_end'
  []
  # --- source and electrode potentials (V), evaluated from the solution / functions
  [U_source_V]
    type = FunctionValuePostprocessor
    execute_on = 'initial timestep_end'
    function = U_source
  []
  [phi_cathode_V]
    type = SideAverageValue
    execute_on = 'initial timestep_end'
    variable = potential
    boundary = left
  []
  [phi_anode_V]
    type = SideAverageValue
    execute_on = 'initial timestep_end'
    variable = potential
    boundary = right
  []
  # --- electrode currents (A) from the user objects that the circuit BCs use (I_out > 0 leaving the plasma)
  [I_out_cathode_A]
    type = ElectrodeTotalCurrentPostprocessor
    execute_on = 'initial timestep_end'
    current = I_cathode_uo
    component = total
  []
  [I_out_cathode_cond_A]
    type = ElectrodeTotalCurrentPostprocessor
    execute_on = 'initial timestep_end'
    current = I_cathode_uo
    component = conduction
  []
  [I_out_cathode_disp_A]
    type = ElectrodeTotalCurrentPostprocessor
    execute_on = 'initial timestep_end'
    current = I_cathode_uo
    component = displacement
  []
  [I_out_anode_A]
    type = ElectrodeTotalCurrentPostprocessor
    execute_on = 'initial timestep_end'
    current = I_anode_uo
    component = total
  []
  [I_out_anode_cond_A]
    type = ElectrodeTotalCurrentPostprocessor
    execute_on = 'initial timestep_end'
    current = I_anode_uo
    component = conduction
  []
  [I_out_anode_disp_A]
    type = ElectrodeTotalCurrentPostprocessor
    execute_on = 'initial timestep_end'
    current = I_anode_uo
    component = displacement
  []
  # --- fields (V/m) and conduction current densities (A/m^2, x component) at fixed points
  [E_cathode]
    type = PointValue
    execute_on = 'initial timestep_end'
    variable = Efield
    point = '1e-6 0 0'
  []
  [E_mid]
    type = PointValue
    execute_on = 'initial timestep_end'
    variable = Efield
    point = '${fparse 0.5 * L + 1e-9} 0 0'
  []
  [E_anode]
    type = PointValue
    execute_on = 'initial timestep_end'
    variable = Efield
    point = '${fparse L - 1e-6} 0 0'
  []
  [jx_cond_cathode]
    type = PointValue
    execute_on = 'initial timestep_end'
    variable = j_total
    point = '1e-6 0 0'
  []
  [jx_cond_mid]
    type = PointValue
    execute_on = 'initial timestep_end'
    variable = j_total
    point = '${fparse 0.5 * L + 1e-9} 0 0'
  []
  [jx_cond_anode]
    type = PointValue
    execute_on = 'initial timestep_end'
    variable = j_total
    point = '${fparse L - 1e-6} 0 0'
  []
  # --- BC-imposed wall fluxes (residual contributions, mol m^-2 s^-1 with the residual sign; L04)
  [r_em_kinetic_cathode]
    type = PointValue
    execute_on = 'initial timestep_end'
    variable = r_em_kinetic
    point = '0 0 0'
  []
  [r_em_see_cathode]
    type = PointValue
    execute_on = 'initial timestep_end'
    variable = r_em_see
    point = '0 0 0'
  []
  [r_Arp_drift_cathode]
    type = PointValue
    execute_on = 'initial timestep_end'
    variable = r_Arp_drift
    point = '0 0 0'
  []
  [r_em_kinetic_anode]
    type = PointValue
    execute_on = 'initial timestep_end'
    variable = r_em_kinetic
    point = '${L} 0 0'
  []
  [r_Arp_drift_anode]
    type = PointValue
    execute_on = 'initial timestep_end'
    variable = r_Arp_drift
    point = '${L} 0 0'
  []
  # --- populations and sources per unit electrode area (m^-2, m^-2 s^-1)
  [N_e_per_area]
    type = ElementIntegralVariablePostprocessor
    execute_on = 'initial timestep_end'
    variable = n_e
  []
  [N_i_per_area]
    type = ElementIntegralVariablePostprocessor
    execute_on = 'initial timestep_end'
    variable = n_Arp
  []
  [S_iz_per_area]
    type = ElementIntegralVariablePostprocessor
    execute_on = 'initial timestep_end'
    variable = S_iz
  []
  [bg_switch_value]
    type = FunctionValuePostprocessor
    execute_on = 'initial timestep_end'
    function = bg_switch
  []
  # --- extrema and table-coverage monitors
  [ne_max]
    type = ElementExtremeValue
    execute_on = 'initial timestep_end'
    variable = n_e
  []
  [ni_max]
    type = ElementExtremeValue
    execute_on = 'initial timestep_end'
    variable = n_Arp
  []
  [ne_min]
    type = ElementExtremeValue
    execute_on = 'initial timestep_end'
    variable = n_e
    value_type = min
  []
  [eps_max_eV]
    type = ElementExtremeValue
    execute_on = 'initial timestep_end'
    variable = mean_energy_eV
  []
  [eps_min_eV]
    type = ElementExtremeValue
    execute_on = 'initial timestep_end'
    variable = mean_energy_eV
    value_type = min
  []
  [EoverN_Arp_max]
    type = ADElementExtremeMaterialProperty
    execute_on = 'initial timestep_end'
    mat_prop = EoverN_Td_Arp
    value_type = max
  []
  [dt_s]
    type = TimestepSize
    execute_on = 'initial timestep_end'
  []
  [nl_its]
    type = NumNonlinearIterations
    execute_on = 'initial timestep_end'
  []
  [t_wall]
    type = PerfGraphData
    execute_on = 'initial timestep_end'
    section_name = Root
    data_type = TOTAL
  []
[]


[Preconditioning]
  [smp]
    type = SMP
    full = true
  []
[]

[Executioner]
  type = Transient
  scheme = implicit-euler
  solve_type = NEWTON
  end_time = ${end_time}
  petsc_options = '-snes_converged_reason'
  petsc_options_iname = '-pc_type -pc_factor_shift_type -pc_factor_shift_amount -pc_factor_mat_solver_type'
  petsc_options_value = 'lu NONZERO 1e-10 mumps'
  # numerical profile C1: per-variable automatic scaling recomputed every step (densities span many
  # decades, so unscaled absolute residuals are meaningless, see L27); tolerances in scaled units for the
  # species. The potential is NOT autoscaled: its scaled penalty row has a round-off floor ~ 1/dt from the
  # backward-Euler displacement current (run R-20261019-223352-7921 stalled at 3e-7 scaled); its raw rows
  # are C/m^2 (Gauss law) and p x volts (circuit) and converge to round-off within the same Newton solve.
  automatic_scaling = true
  compute_scaling_once = false
  ignore_variables_for_autoscaling = 'potential'
  nl_rel_tol = 1e-8
  nl_abs_tol = 1e-10
  nl_forced_its = 1
  line_search = none
  nl_max_its = 20
  dtmin = 1e-16
  dtmax = ${dt_max}
  [TimeStepper]
    type = IterationAdaptiveDT
    dt = 1e-11
    growth_factor = 1.2
    cutback_factor = 0.4
    optimal_iterations = 10
    timestep_limiting_postprocessor = 'dt_lim_Ne dt_lim_I'   # VC3 limiter (inactive by default)
  []
[]

[Outputs]
  [csv]               # scalar postprocessors every step; the Times reporter is not written (one file per step otherwise)
    type = FlushedCSV   # patch 0005: also <base>_csv_journal.csv, flushed every row (L35)
    precision = 17
    journal_precision = 17
    execute_reporters_on = NONE
    journal_only = true   # patch 0006: journal only (no full-table rewrite per step)
  []
  [console]           # PD20 v3: residual lines kept (step log); per-step postprocessor table not printed
    type = Console
    execute_postprocessors_on = NONE
  []
  [xt]                # PD20 v3: step-interval fields for space-time maps (NOT a sync output: no forced times)
    type = Exodus
    time_step_interval = 200
  []
  [profiles]
    type = Exodus
    sync_times = ${src_t}   # waveform nodes (static list, restart-safe): every slope change is a step boundary
    sync_only = true
  []
  [checkpoint]
    type = Checkpoint
    time_step_interval = 10
    num_files = 1000000
  []
[]

[Debug]
  show_var_residual_norms = false
[]
