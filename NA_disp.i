E = 21e4 #MPa= 210 GPa
nu = 0.3     #
gc = 56     #KJ/m2 = MPa.mm=N/mm
l = 1    #mm

#umax = 0.0005
period = 0.001
num_cycle = 60000000
end_time = ${fparse period * num_cycle}
#deltat = ${fparse 1000 * period} 
t_ramp = 0 #0.5    # 上升时间，可以改成你想要的值，单位同 t

# ====== Dogbone load F_top2_top ======
F_top2     = 3627      # 441.90        # N, Max-load
l_top2     = 20          # mm, Radius
thickness  = 1.0           # mm, 2D Unit thickness
p_top2     = ${fparse -1*F_top2/(l_top2*thickness)}   # MPa = N/mm^2 



[GlobalParams]
  displacements = 'disp_x disp_y'
[]
[MultiApps]
  [crack]
    type = TransientMultiApp
    input_files = 'NA_f.i'
  []
[]

[Transfers]
  [to_disp_x]
    type = MultiAppCopyTransfer
    to_multi_app = 'crack'
    source_variable = 'disp_x'
    variable = 'disp_x'
  []
  [to_disp_y]
    type = MultiAppCopyTransfer
    to_multi_app = 'crack'
    source_variable = 'disp_y'
    variable = 'disp_y'
  []
  [to_CLA]
    type = MultiAppCopyTransfer
    to_multi_app = 'crack'
    source_variable = 'n_cycle'
    variable = 'n_cycle'
  []
  [from_d]
    type = MultiAppCopyTransfer
    from_multi_app = 'crack'
    source_variable = 'd'
    variable = 'd'
  []
  [from_current_fatigue]
    type = MultiAppCopyTransfer
    from_multi_app = 'crack'
    source_variable = 'current_fatigue'
    variable = 'current_fatigue'
  []
  [from_accumulate_fatigue]
    type = MultiAppCopyTransfer
    from_multi_app = 'crack'
    source_variable = 'bar_alpha'
    variable = 'bar_alpha'
  []
  [from_fatigue_function]
    type = MultiAppCopyTransfer
    from_multi_app = 'crack'
    source_variable = 'f_alpha'
    variable = 'f_alpha'
  []
  [from_kappa]
    type = MultiAppCopyTransfer
    from_multi_app = 'crack'
    source_variable = 'kappa_op'
    variable = 'kappa_op'
  []
[]

[Mesh]
  file = dogbone5.inp
  uniform_refine = 0
  skip_partitioning = true
  construct_side_list_from_node_list=true
[]

[Physics/SolidMechanics/QuasiStatic]
  [./All]
    add_variables = true
    strain = FINITE
    incremental = true
    additional_generate_output = 'stress_xx stress_yy stress_xy'
    use_automatic_differentiation=false
    strain_base_name = uncracked
    decomposition_method = EigenSolution
  [../]
[../]


[AuxVariables]
  [./d]
  []
  [./bounds_dummy]
  [../]
  [./current_fatigue]
    order = CONSTANT
    family = MONOMIAL
  []
  [./bar_alpha]
    order = CONSTANT
    family = MONOMIAL
  []
  [./f_alpha]
    order = CONSTANT
    family = MONOMIAL
  []
  [./kappa_op]
    order = FIRST
    family = MONOMIAL
  []
  [./n_cycle]
    order = CONSTANT
    family = MONOMIAL
  [../]
[]

[AuxKernels]
  [./n_cycle_aux]
    type = FunctionAux
    variable = n_cycle
    function = current_cycle
  [../]
[]

[Functions]
  [./current_cycle]
    type = ParsedFunction
    expression = 't / ${period}'
  [../]
  [./top_load]
    type = ParsedFunction
    # 0 <= t < t_ramp:  线性从 0 到 p_top2
    # t >= t_ramp:      恒定为 p_top2
    expression = 'if(t < ${t_ramp}, ${p_top2} * t / ${t_ramp}, ${p_top2})'
  [../]
[]

[BCs] # 2: top,   3:bottom
  [./top2_pressure_y]
    type       = ADPressure
    boundary   = 'up'
    variable   = disp_y
  # component  = 1
    function   = 'top_load' #'${p_top2}'
  [../]
  [./fix_bottom2_y]
    type = DirichletBC
    variable = disp_y
    boundary = 'bottom'
    value = 0
  [../]
  [./fix_bottom2_x]
    type = DirichletBC
    variable = disp_x
    boundary = 'bottom up'
    value = 0
  [../]
[]


[Materials]
  [./pfbulkmat]
    type = GenericConstantMaterial
    prop_names =  'gc     l     '
    prop_values = '${gc}  ${l}  ' #Gc:MPa mm
  [../]
  [./elasticity_tensor]
    type = ComputeIsotropicElasticityTensor #Constitutive law here
    poissons_ratio = ${nu}
    youngs_modulus = ${E} #MPa
    base_name = uncracked
  [../]
  [./trial_stress]
    type = ComputeFiniteStrainElasticStress
    base_name = uncracked
  [../]
  [./degradation] # Define w(d)
    type = DerivativeParsedMaterial
    property_name = degradation
    coupled_variables = 'd'
    expression = '(1-d)^p*(1-k)+k'
    constant_names       = 'p k'
    constant_expressions = '2 1e-6'
    derivative_order = 2
  [../]
  [./cracked_stress]
    type = ComputePFFStress
    c = d
    E_name = E_el
    D_name = degradation
    decomposition = spectral
    use_current_history_variable = true
    uncracked_base_name = uncracked
    finite_strain_model = true
  [../]
[]

[Postprocessors]
  [./cycle_current]
    type = ElementAverageValue
    variable = n_cycle
  [../]
  [./max_current]
    type = ElementExtremeValue
    variable = current_fatigue
  [../]
  [./max_accumulate]
    type = ElementExtremeValue
    variable = bar_alpha
  [../]
  [./top_stress_yy]
    type = SideAverageValue
    variable = stress_yy
    boundary = 'up'
  [../]
  [./av_disp_y]
    type = SideAverageValue
    variable = disp_y
    boundary = 'up'
  [../]
  [./crack_area]
    type = ElementIntegralVariablePostprocessor
    variable = d
  [../]
  [./max_d]
    type = NodalExtremeValue
    variable = d
  [../]
  #[./dt]
  #  type = TimestepSize
  #[../]
  #[./z_n_nl_its]
  #  type = NumNonlinearIterations
  #  accumulate_over_step = true
  #[../]
  #[./z_n_picard_its]
  #  type = NumFixedPointIterations
  #[../]
  [./run_time]
    type = PerfGraphData
    data_type = TOTAL
    section_name = Root
  [../]
    [./top_load_pp]
    type = FunctionValuePostprocessor
    function = top_load      # 就是你上面定义的加载函数
    point = '0 0 0'          # 随便一个点，函数只依赖 t
    execute_on = 'TIMESTEP_END'
  [../]
[]


[Preconditioning]
  [./smp]
    type = SMP
    full = true
 [../]
[]

[Adaptivity]
  marker = combo
  initial_marker = init_refine
  max_h_level = 1                 # 0.2 / 2^6 = 0.003125 < ℓ/3 ≈ 0.00533
  cycles_per_step = 2
  recompute_markers_during_cycles = true

  [./Indicators]
    [./jump]
      type = GradientJumpIndicator
      variable = d
    [../]
  [../]


  [./Markers]
#    [./band]
#      type = ValueRangeMarker
#      variable = d
#      lower_bound = 0.1
#      upper_bound = 0.99
#      buffer_size = 0.02
#      third_state = DO_NOTHING
#    [../]

    [./err]
     type = ErrorFractionMarker
      indicator = jump
      refine  = 0.3              # 只跟随最陡的 8% 区域
      coarsen = 0
    [../]

   [./combo]
     type = ComboMarker
#    markers = 'band err'
     markers = 'err'
#     markers = 'band'
   [../]
   [../]
[]

[Executioner]
  type = Transient

  solve_type = NEWTON
  petsc_options_iname = '-pc_type -pc_factor_mat_solver_package '
  petsc_options_value = 'lu       superlu_dist                  '
  #solve_type = PJFNK
  #petsc_options_iname = '-pc_type'
  #petsc_options_value = 'lu'
  automatic_scaling = true

  nl_rel_tol = 1e-5
  nl_abs_tol = 1e-6

  [./TimeStepper]
    type = IterationAdaptiveDT
    dt = 5e-2
    optimal_iterations = 12
    cutback_factor = 0.3 
    growth_factor = 1.2
  [../]
  #dt = ${deltat}
  end_time = ${end_time}
  #num_steps=1
  fixed_point_max_its = 12
  nl_max_its = 16
  l_max_its = 20  
  accept_on_max_fixed_point_iteration = true
  fixed_point_rel_tol = 1e-5
  fixed_point_abs_tol = 1e-6
[]

[Outputs]
  file_base=A_Dogbone2
  exodus = true
  #perf_graph = true
  csv = true
  time_step_interval = 1
[]