// 82f6fe66f0cae6ba
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> view: array<f32>;
@group(0) @binding(3) var<storage, read_write> high: array<f32>;
@group(0) @binding(4) var<storage, read_write> ground: array<f32>;
@group(0) @binding(5) var<storage, read_write> things: array<i32>;
@group(0) @binding(6) var<storage, read_write> shapes: array<i32>;
@group(0) @binding(7) var<storage, read_write> forms: array<f32>;
@group(0) @binding(8) var<storage, read_write> photo: array<i32>;
@group(0) @binding(9) var<storage, read_write> walls: array<i32>;
@group(0) @binding(10) var<storage, read_write> far: array<f32>;
@group(0) @binding(11) var<storage, read_write> farPhoto: array<i32>;
@group(0) @binding(12) var<storage, read_write> sheet: array<i32>;
@group(0) @binding(13) var<storage, read_write> light: array<f32>;
@group(0) @binding(14) var<storage, read_write> depth: array<f32>;
@group(0) @binding(15) var<storage, read_write> matte: array<f32>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
}

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

fn tc_fmax(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) & bitcast<u32>(b)); }
  return select(b, a, a > b);
}

fn tc_fmin(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) | bitcast<u32>(b)); }
  return select(b, a, a < b);
}

fn tc_pow(x: f32, y: f32) -> f32 {
  if (y == 0.0f) { return 1.0f; }
  if (x >= 0.0f || floor(y) != y) { return pow(x, y); }
  let p = pow(-x, y);
  return select(p, -p, abs(y) < 16777216.0f && (i32(y) & 1i) == 1i);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn City_draw(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var turn: i32;
  var wide: i32;
  var tall: i32;
  var square: i32;
  var v8: i32;
  var v9: i32;
  var v11: i32;
  var v12: i32;
  var v15: i32;
  var v16: i32;
  var v19: i32;
  var id: i32;
  var ox: f32;
  var oy: f32;
  var oz: f32;
  var focal: f32;
  var v29: i32;
  var px: f32;
  var v36: i32;
  var py: f32;
  var sx: f32;
  var sy: f32;
  var dx: f32;
  var dy: f32;
  var dz: f32;
  var one: f32;
  var dx_1: f32;
  var dy_1: f32;
  var dz_1: f32;
  var lx: f32;
  var ly: f32;
  var lz: f32;
  var night: f32;
  var built: f32;
  var lens: i32;
  var rim: f32;
  var v134: bool;
  var t0: i32;
  var reach: f32;
  var day: f32;
  var lights: f32;
  var v152: bool;
  var v154: bool;
  var smoke: f32;
  var v161: f32;
  var v163: f32;
  var v167: f32;
  var v171: f32;
  var v175: f32;
  var v179: f32;
  var v183: f32;
  var v184: f32;
  var v189: f32;
  var v193: f32;
  var v198: f32;
  var v202: f32;
  var v206: f32;
  var max_: f32;
  var v211: f32;
  var v215: f32;
  var max_1: f32;
  var v217: bool;
  var v221: f32;
  var v225: f32;
  var v229: f32;
  var v230: i32;
  var v231: f32;
  var shine: f32;
  var v233: f32;
  var v234: f32;
  var ny: f32;
  var v240: i32;
  var v242: bool;
  var v243: bool;
  var v246: f32;
  var v249: f32;
  var v250: f32;
  var ey: f32;
  var v251: bool;
  var v253: bool;
  var v255: bool;
  var v256: bool;
  var v257: bool;
  var v261: f32;
  var v268: f32;
  var v270: f32;
  var v273: f32;
  var v276: f32;
  var v279: f32;
  var bounce: i32;
  var share: f32;
  var ox_1: f32;
  var oy_1: f32;
  var dx_2: f32;
  var dy_2: f32;
  var oz_1: f32;
  var dz_2: f32;
  var way: f32;
  var allR: f32;
  var allG: f32;
  var allB: f32;
  var matteR: f32;
  var matteG: f32;
  var matteB: f32;
  var first: f32;
  var faces: f32;
  var abs_: f32;
  var v295: bool;
  var ax: f32;
  var abs_1: f32;
  var v3569: bool;
  var ay: f32;
  var x1: f32;
  var x2: f32;
  var y1: f32;
  var y2: f32;
  var in: f32;
  var out: f32;
  var max_2: f32;
  var v3582: f32;
  var v3584: f32;
  var v3585: f32;
  var ey_1: f32;
  var v3586: bool;
  var v3587: bool;
  var v3588: bool;
  var v3589: bool;
  var v3590: bool;
  var k: i32;
  var outside: f32;
  var k0: i32;
  var v297: bool;
  var v3595: f32;
  var v3596: f32;
  var v6603: f32;
  var v6604: f32;
  var ax_1: f32;
  var ay_1: f32;
  var x1_1: f32;
  var x2_1: f32;
  var y1_1: f32;
  var y2_1: f32;
  var in_1: f32;
  var out_1: f32;
  var max_3: f32;
  var v7980: f32;
  var a: f32;
  var v299: f32;
  var v300: bool;
  var world: i32;
  var cells: i32;
  var smalls: i32;
  var bigs: i32;
  var here: i32;
  var reach_1: f32;
  var most: f32;
  var v3610: bool;
  var v7987: f32;
  var v6607: f32;
  var v8496: f32;
  var v7982: f32;
  var left: f32;
  var up: f32;
  var wide_1: f32;
  var v3619: f32;
  var v3620: f32;
  var v3621: bool;
  var i: i32;
  var state: i32;
  var t: f32;
  var found: f32;
  var x: f32;
  var y: f32;
  var z: f32;
  var bx: f32;
  var by: f32;
  var tx: f32;
  var ty: f32;
  var v6620: f32;
  var low: f32;
  var v6623: i32;
  var v6624: i32;
  var v6627: i32;
  var v6628: i32;
  var bx_1: f32;
  var by_1: f32;
  var tx_1: f32;
  var ty_1: f32;
  var v6645: f32;
  var low_1: f32;
  var v6648: i32;
  var v6651: i32;
  var floor_: f32;
  var floor_1: f32;
  var tx_2: f32;
  var ty_2: f32;
  var v6668: f32;
  var v6670: f32;
  var low_2: f32;
  var cell: i32;
  var gx: f32;
  var gy: f32;
  var ix: i32;
  var iy: i32;
  var fx: f32;
  var fy: f32;
  var at: i32;
  var v3659: f32;
  var a_1: f32;
  var gx_1: f32;
  var gy_1: f32;
  var ix_1: i32;
  var iy_1: i32;
  var fx_1: f32;
  var fy_1: f32;
  var at_1: i32;
  var v3693: f32;
  var b: f32;
  var best: f32;
  var best_1: f32;
  var layer: i32;
  var v3721: f32;
  var layer_1: i32;
  var best_2: f32;
  var v3722: i32;
  var v6689: i32;
  var what: i32;
  var v6691: bool;
  var what_1: i32;
  var at_2: i32;
  var many: i32;
  var v8002: i32;
  var mx: f32;
  var v8005: i32;
  var my: f32;
  var dx_3: f32;
  var dy_3: f32;
  var v8008: i32;
  var i_1: i32;
  var last: f32;
  var is: i32;
  var wall: i32;
  var w: i32;
  var ax_2: f32;
  var ay_2: f32;
  var bx_2: f32;
  var by_2: f32;
  var turn_1: f32;
  var v8026: f32;
  var v8028: f32;
  var s: f32;
  var along: f32;
  var v8040: i32;
  var v8042: i32;
  var last_1: f32;
  var is_1: i32;
  var is_2: i32;
  var now: i32;
  var at_3: i32;
  var many_1: i32;
  var v6699: i32;
  var v6700: bool;
  var v6701: bool;
  var v6702: bool;
  var v6703: bool;
  var v6704: bool;
  var step_: i32;
  var go: i32;
  var a_2: f32;
  var wall_1: i32;
  var now_1: i32;
  var before: i32;
  var found_1: f32;
  var i_2: i32;
  var next: f32;
  var through: i32;
  var left_1: i32;
  var one_1: i32;
  var w_1: i32;
  var ax_3: f32;
  var ay_3: f32;
  var bx_3: f32;
  var by_3: f32;
  var turn_2: f32;
  var s_1: f32;
  var along_1: f32;
  var left_2: i32;
  var next_1: f32;
  var through_1: i32;
  var left_3: i32;
  var r: i32;
  var max_4: f32;
  var v6770: f32;
  var year: f32;
  var step_1: f32;
  var came: f32;
  var v8048: f32;
  var max_5: f32;
  var v8059: f32;
  var max_6: f32;
  var v8069: f32;
  var max_7: f32;
  var is_3: f32;
  var x_1: f32;
  var y_1: f32;
  var z_1: f32;
  var steep: f32;
  var v8503: i32;
  var k_1: i32;
  var b_1: f32;
  var a_3: f32;
  var steep_1: f32;
  var forms_val: f32;
  var cos_: f32;
  var sin_: f32;
  var u: f32;
  var v: f32;
  var v8528: f32;
  var v8532: f32;
  var forms_val_1: f32;
  var v8536: f32;
  var v8539: f32;
  var h: f32;
  var above: f32;
  var steep_2: f32;
  var h_1: f32;
  var cos_1: f32;
  var sin_1: f32;
  var u_1: f32;
  var v_1: f32;
  var v8750: f32;
  var v8755: f32;
  var v8757: f32;
  var v8760: f32;
  var v8763: f32;
  var h_2: f32;
  var rise: f32;
  var b_2: f32;
  var b_3: f32;
  var a_4: f32;
  var v8095: f32;
  var v6793: f32;
  var found_2: f32;
  var go_1: i32;
  var go_2: i32;
  var found_3: f32;
  var pair: i32;
  var v6799: bool;
  var v6800: i32;
  var now_2: i32;
  var v6803: i32;
  var before_1: i32;
  var go_3: i32;
  var go_4: i32;
  var a_5: f32;
  var wall_2: i32;
  var now_3: i32;
  var before_2: i32;
  var found_4: f32;
  var best_3: f32;
  var thing: i32;
  var j: i32;
  var best_4: f32;
  var s_2: f32;
  var v3747: i32;
  var v3749: f32;
  var v3751: f32;
  var v3755: f32;
  var v3756: bool;
  var from_: i32;
  var thing_1: i32;
  var gx_2: f32;
  var gy_2: f32;
  var ix_2: i32;
  var iy_2: i32;
  var fx_2: f32;
  var fy_2: f32;
  var at_4: i32;
  var v6831: f32;
  var a_6: f32;
  var b_4: f32;
  var v6855: f32;
  var max_8: f32;
  var v6873: f32;
  var high_1: f32;
  var gx_3: f32;
  var gy_3: f32;
  var ix_3: i32;
  var iy_3: i32;
  var fx_3: f32;
  var fy_3: f32;
  var at_5: i32;
  var v6896: f32;
  var a_7: f32;
  var b_5: f32;
  var d: f32;
  var round_: f32;
  var is_4: i32;
  var h_3: i32;
  var h_4: i32;
  var h_5: i32;
  var h_6: i32;
  var is_5: i32;
  var is_6: i32;
  var best_5: f32;
  var best_6: f32;
  var out_2: f32;
  var state_1: i32;
  var found_5: f32;
  var state_2: i32;
  var t_1: f32;
  var found_6: f32;
  var v3763: f32;
  var outside_1: f32;
  var k0_1: i32;
  var v301: bool;
  var min_: f32;
  var x0: f32;
  var y0: f32;
  var v306: bool;
  var i_3: i32;
  var state_3: i32;
  var t_2: f32;
  var last_2: f32;
  var x_2: f32;
  var y_2: f32;
  var z_2: f32;
  var gx_4: f32;
  var gy_4: f32;
  var ix_4: i32;
  var iy_4: i32;
  var fx_4: f32;
  var fy_4: f32;
  var iy_off: i32;
  var at_6: i32;
  var v3792: f32;
  var v3799: f32;
  var v3811: f32;
  var at_7: i32;
  var high_2: f32;
  var mx_1: f32;
  var my_1: f32;
  var k_2: i32;
  var is_7: i32;
  var v8098: bool;
  var v8547: f32;
  var v8556: f32;
  var is_8: i32;
  var v7001: f32;
  var over: f32;
  var state_4: i32;
  var t_3: f32;
  var last_3: f32;
  var k_3: i32;
  var a_8: f32;
  var b_6: f32;
  var m: f32;
  var v3864: f32;
  var v3867: f32;
  var v3870: f32;
  var gx_5: f32;
  var gy_5: f32;
  var ix_5: i32;
  var iy_5: i32;
  var fx_5: f32;
  var fy_5: f32;
  var iy_off_1: i32;
  var at_8: i32;
  var v3882: f32;
  var v3889: f32;
  var v3901: f32;
  var at_9: i32;
  var high_3: f32;
  var mx_2: f32;
  var my_2: f32;
  var k_4: i32;
  var is_9: i32;
  var v8101: bool;
  var v8564: f32;
  var v8573: f32;
  var is_10: i32;
  var v7011: f32;
  var a_9: f32;
  var b_7: f32;
  var found_7: f32;
  var t_4: f32;
  var v310: f32;
  var v311: f32;
  var world_1: i32;
  var cells_1: i32;
  var smalls_1: i32;
  var bigs_1: i32;
  var view_val: f32;
  var view_val_1: f32;
  var v3949: bool;
  var i_4: i32;
  var state_5: i32;
  var t_5: f32;
  var found_8: f32;
  var x_3: f32;
  var y_3: f32;
  var z_3: f32;
  var bx_4: f32;
  var by_4: f32;
  var tx_3: f32;
  var ty_3: f32;
  var v7025: f32;
  var low_3: f32;
  var v7028: i32;
  var v7029: i32;
  var v7032: i32;
  var v7033: i32;
  var bx_5: f32;
  var by_5: f32;
  var tx_4: f32;
  var ty_4: f32;
  var v7050: f32;
  var low_4: f32;
  var v7053: i32;
  var v7056: i32;
  var floor_2: f32;
  var floor_3: f32;
  var tx_5: f32;
  var ty_5: f32;
  var v7073: f32;
  var v7075: f32;
  var low_5: f32;
  var cell_1: i32;
  var gx_6: f32;
  var gy_6: f32;
  var ix_6: i32;
  var iy_6: i32;
  var fx_6: f32;
  var fy_6: f32;
  var at_10: i32;
  var v3987: f32;
  var a_10: f32;
  var gx_7: f32;
  var gy_7: f32;
  var ix_7: i32;
  var iy_7: i32;
  var fx_7: f32;
  var fy_7: f32;
  var at_11: i32;
  var v4020: f32;
  var b_8: f32;
  var best_7: f32;
  var best_8: f32;
  var v4048: f32;
  var layer_2: i32;
  var best_9: f32;
  var v7094: i32;
  var what_2: i32;
  var v7096: bool;
  var what_3: i32;
  var at_12: i32;
  var many_2: i32;
  var v8108: i32;
  var mx_3: f32;
  var v8111: i32;
  var my_3: f32;
  var dx_4: f32;
  var dy_4: f32;
  var v8114: i32;
  var i_5: i32;
  var last_4: f32;
  var is_11: i32;
  var wall_3: i32;
  var w_2: i32;
  var ax_4: f32;
  var ay_4: f32;
  var bx_6: f32;
  var by_6: f32;
  var turn_3: f32;
  var v8132: f32;
  var v8134: f32;
  var s_3: f32;
  var along_2: f32;
  var v8146: i32;
  var v8148: i32;
  var last_5: f32;
  var is_12: i32;
  var is_13: i32;
  var now_4: i32;
  var at_13: i32;
  var many_3: i32;
  var v7104: i32;
  var v7105: bool;
  var v7106: bool;
  var v7107: bool;
  var v7108: bool;
  var v7109: bool;
  var step_2: i32;
  var go_5: i32;
  var a_11: f32;
  var wall_4: i32;
  var now_5: i32;
  var before_3: i32;
  var found_9: f32;
  var i_6: i32;
  var next_2: f32;
  var through_2: i32;
  var left_4: i32;
  var one_2: i32;
  var w_3: i32;
  var ax_5: f32;
  var ay_5: f32;
  var bx_7: f32;
  var by_7: f32;
  var turn_4: f32;
  var s_4: f32;
  var along_3: f32;
  var left_5: i32;
  var next_3: f32;
  var through_3: i32;
  var left_6: i32;
  var r_1: i32;
  var max_9: f32;
  var v7175: f32;
  var year_1: f32;
  var step_3: f32;
  var came_1: f32;
  var v8154: f32;
  var max_10: f32;
  var v8165: f32;
  var max_11: f32;
  var v8175: f32;
  var max_12: f32;
  var is_14: f32;
  var x_4: f32;
  var y_4: f32;
  var z_4: f32;
  var steep_3: f32;
  var v8578: i32;
  var k_5: i32;
  var b_9: f32;
  var a_12: f32;
  var steep_4: f32;
  var forms_val_2: f32;
  var cos_2: f32;
  var sin_2: f32;
  var u_2: f32;
  var v_2: f32;
  var v8603: f32;
  var v8607: f32;
  var forms_val_3: f32;
  var v8611: f32;
  var v8614: f32;
  var h_7: f32;
  var above_1: f32;
  var steep_5: f32;
  var h_8: f32;
  var cos_3: f32;
  var sin_3: f32;
  var u_3: f32;
  var v_3: f32;
  var v8783: f32;
  var v8788: f32;
  var v8790: f32;
  var v8793: f32;
  var v8796: f32;
  var h_9: f32;
  var rise_1: f32;
  var b_10: f32;
  var b_11: f32;
  var a_13: f32;
  var v8201: f32;
  var v7198: f32;
  var found_10: f32;
  var go_6: i32;
  var go_7: i32;
  var found_11: f32;
  var pair_1: i32;
  var v7204: bool;
  var v7205: i32;
  var now_6: i32;
  var v7208: i32;
  var before_4: i32;
  var go_8: i32;
  var go_9: i32;
  var a_14: f32;
  var wall_5: i32;
  var now_7: i32;
  var before_5: i32;
  var found_12: f32;
  var best_10: f32;
  var thing_2: i32;
  var j_1: i32;
  var best_11: f32;
  var s_5: f32;
  var v4073: f32;
  var v4075: f32;
  var v4079: f32;
  var thing_3: i32;
  var gx_8: f32;
  var gy_8: f32;
  var ix_8: i32;
  var iy_8: i32;
  var fx_8: f32;
  var fy_8: f32;
  var at_14: i32;
  var v4101: f32;
  var a_15: f32;
  var b_12: f32;
  var max_13: f32;
  var high_4: f32;
  var gx_9: f32;
  var gy_9: f32;
  var ix_9: i32;
  var iy_9: i32;
  var fx_9: f32;
  var fy_9: f32;
  var at_15: i32;
  var v4162: f32;
  var a_16: f32;
  var b_13: f32;
  var v4192: f32;
  var round_1: f32;
  var is_15: i32;
  var h_10: i32;
  var h_11: i32;
  var h_12: i32;
  var h_13: i32;
  var is_16: i32;
  var is_17: i32;
  var best_12: f32;
  var best_13: f32;
  var out_3: f32;
  var state_6: i32;
  var found_13: f32;
  var state_7: i32;
  var t_6: f32;
  var found_14: f32;
  var v4209: f32;
  var max_14: f32;
  var x0_1: f32;
  var y0_1: f32;
  var v317: bool;
  var i_7: i32;
  var state_8: i32;
  var t_7: f32;
  var last_6: f32;
  var x_5: f32;
  var y_5: f32;
  var z_5: f32;
  var gx_10: f32;
  var gy_10: f32;
  var ix_10: i32;
  var iy_10: i32;
  var fx_10: f32;
  var fy_10: f32;
  var iy_off_2: i32;
  var at_16: i32;
  var v4238: f32;
  var v4245: f32;
  var v4257: f32;
  var at_17: i32;
  var high_5: f32;
  var mx_4: f32;
  var my_4: f32;
  var k_6: i32;
  var is_18: i32;
  var v8204: bool;
  var v8622: f32;
  var v8631: f32;
  var is_19: i32;
  var v7276: f32;
  var over_1: f32;
  var state_9: i32;
  var t_8: f32;
  var last_7: f32;
  var k_7: i32;
  var a_17: f32;
  var b_14: f32;
  var m_1: f32;
  var v4310: f32;
  var v4313: f32;
  var v4316: f32;
  var gx_11: f32;
  var gy_11: f32;
  var ix_11: i32;
  var iy_11: i32;
  var fx_11: f32;
  var fy_11: f32;
  var iy_off_3: i32;
  var at_18: i32;
  var v4328: f32;
  var v4335: f32;
  var v4347: f32;
  var at_19: i32;
  var high_6: f32;
  var mx_5: f32;
  var my_5: f32;
  var k_8: i32;
  var is_20: i32;
  var v8207: bool;
  var v8639: f32;
  var v8648: f32;
  var is_21: i32;
  var v7286: f32;
  var a_18: f32;
  var b_15: f32;
  var found_15: f32;
  var t_9: f32;
  var near: i32;
  var near_1: i32;
  var t_10: f32;
  var k0_2: i32;
  var max_15: f32;
  var v326: f32;
  var v328: f32;
  var v330: f32;
  var v333: f32;
  var cx: f32;
  var cy: f32;
  var v337: f32;
  var v338: f32;
  var bx_8: f32;
  var by_8: f32;
  var fx_12: f32;
  var fy_12: f32;
  var fx_13: f32;
  var fy_13: f32;
  var ix_12: i32;
  var iy_12: i32;
  var ix_off: i32;
  var iy_off_4: i32;
  var h_14: i32;
  var h_15: i32;
  var v361: f32;
  var v363: i32;
  var h_16: i32;
  var h_17: i32;
  var v373: f32;
  var v375: i32;
  var h_18: i32;
  var h_19: i32;
  var v382: f32;
  var h_20: i32;
  var h_21: i32;
  var v399: f32;
  var v401: f32;
  var bx_9: f32;
  var by_9: f32;
  var fx_14: f32;
  var fy_14: f32;
  var fx_15: f32;
  var fy_15: f32;
  var ix_13: i32;
  var iy_13: i32;
  var ix_off_1: i32;
  var iy_off_5: i32;
  var h_22: i32;
  var h_23: i32;
  var v416: f32;
  var v418: i32;
  var h_24: i32;
  var h_25: i32;
  var v428: f32;
  var v430: i32;
  var h_26: i32;
  var h_27: i32;
  var v437: f32;
  var h_28: i32;
  var h_29: i32;
  var v456: f32;
  var v457: f32;
  var bx_10: f32;
  var by_10: f32;
  var fx_16: f32;
  var fy_16: f32;
  var fx_17: f32;
  var fy_17: f32;
  var ix_14: i32;
  var iy_14: i32;
  var ix_off_2: i32;
  var iy_off_6: i32;
  var h_30: i32;
  var h_31: i32;
  var v472: f32;
  var v474: i32;
  var h_32: i32;
  var h_33: i32;
  var v484: f32;
  var v486: i32;
  var h_34: i32;
  var h_35: i32;
  var v493: f32;
  var h_36: i32;
  var h_37: i32;
  var v511: f32;
  var v512: f32;
  var bx_11: f32;
  var by_11: f32;
  var fx_18: f32;
  var fy_18: f32;
  var fx_19: f32;
  var fy_19: f32;
  var ix_15: i32;
  var iy_15: i32;
  var ix_off_3: i32;
  var iy_off_7: i32;
  var h_38: i32;
  var h_39: i32;
  var v527: f32;
  var v529: i32;
  var h_40: i32;
  var h_41: i32;
  var v539: f32;
  var v541: i32;
  var h_42: i32;
  var h_43: i32;
  var v548: f32;
  var h_44: i32;
  var h_45: i32;
  var cloud: f32;
  var max_16: f32;
  var max_17: f32;
  var is_22: f32;
  var max_18: f32;
  var white: f32;
  var v594: f32;
  var r_2: f32;
  var g: f32;
  var b_16: f32;
  var toward: f32;
  var glow: f32;
  var r_3: f32;
  var g_1: f32;
  var b_17: f32;
  var west: f32;
  var v629: f32;
  var h_46: i32;
  var h_47: i32;
  var star: f32;
  var dark: f32;
  var hazeR: f32;
  var hazeG: f32;
  var hazeB: f32;
  var r_4: f32;
  var g_2: f32;
  var b_18: f32;
  var x_6: f32;
  var y_6: f32;
  var z_6: f32;
  var v696: f32;
  var pixel: f32;
  var v697: bool;
  var v698: bool;
  var v7296: f32;
  var v4386: f32;
  var v8213: f32;
  var v7290: f32;
  var v7291: bool;
  var here_1: i32;
  var met: i32;
  var wall_6: i32;
  var before_6: i32;
  var v703: bool;
  var layer_3: i32;
  var roof: i32;
  var gx_12: f32;
  var gy_12: f32;
  var ix_16: i32;
  var iy_16: i32;
  var fx_20: f32;
  var fy_20: f32;
  var iy_off_8: i32;
  var v715: i32;
  var at_20: i32;
  var v718: f32;
  var v725: f32;
  var v737: f32;
  var max_19: f32;
  var now_8: f32;
  var kind: i32;
  var now_9: f32;
  var now_10: f32;
  var kind_1: i32;
  var real: f32;
  var gx_13: f32;
  var gy_13: f32;
  var ix_17: i32;
  var iy_17: i32;
  var fx_21: f32;
  var fy_21: f32;
  var iy_off_9: i32;
  var v795: f32;
  var v796: f32;
  var k_9: i32;
  var white_1: f32;
  var all: f32;
  var is_23: f32;
  var v4393: i32;
  var v4398: i32;
  var at_21: i32;
  var a_19: f32;
  var b_19: f32;
  var v4432: f32;
  var v4438: f32;
  var white_2: f32;
  var all_1: f32;
  var v4443: f32;
  var at_22: i32;
  var a_20: f32;
  var b_20: f32;
  var v4479: f32;
  var v4480: f32;
  var a_21: f32;
  var b_21: f32;
  var v4504: f32;
  var v4505: f32;
  var a_22: f32;
  var b_22: f32;
  var v4525: f32;
  var v4526: f32;
  var v4527: bool;
  var gx_14: f32;
  var ix_18: i32;
  var fx_22: f32;
  var at_23: i32;
  var v803: f32;
  var gx_15: f32;
  var ix_19: i32;
  var fx_23: f32;
  var at_24: i32;
  var v828: f32;
  var nx: f32;
  var gy_14: f32;
  var iy_18: i32;
  var fy_22: f32;
  var at_25: i32;
  var gy_15: f32;
  var iy_19: i32;
  var fy_23: f32;
  var at_26: i32;
  var ny_1: f32;
  var one_3: f32;
  var from_1: i32;
  var ax_6: f32;
  var ay_6: f32;
  var v923: f32;
  var v925: f32;
  var bx_12: f32;
  var by_12: f32;
  var fx_24: f32;
  var fy_24: f32;
  var fx_25: f32;
  var fy_25: f32;
  var ix_20: i32;
  var iy_20: i32;
  var ix_off_4: i32;
  var iy_off_10: i32;
  var h_48: i32;
  var h_49: i32;
  var v946: f32;
  var v948: i32;
  var h_50: i32;
  var h_51: i32;
  var v958: f32;
  var v960: i32;
  var h_52: i32;
  var h_53: i32;
  var v967: f32;
  var h_54: i32;
  var h_55: i32;
  var grain: f32;
  var gx_16: f32;
  var gy_16: f32;
  var ix_21: i32;
  var iy_21: i32;
  var fx_26: f32;
  var fy_26: f32;
  var at_27: i32;
  var v997: f32;
  var a_23: f32;
  var b_23: f32;
  var v1020: f32;
  var v1024: f32;
  var a_24: f32;
  var b_24: f32;
  var v1051: f32;
  var a_25: f32;
  var b_25: f32;
  var v1073: f32;
  var e: f32;
  var gx_17: f32;
  var ix_22: i32;
  var fx_27: f32;
  var at_28: i32;
  var v1083: f32;
  var gx_18: f32;
  var ix_23: i32;
  var fx_28: f32;
  var at_29: i32;
  var v1108: f32;
  var v1128: f32;
  var nx_1: f32;
  var gy_17: f32;
  var iy_22: i32;
  var fy_27: f32;
  var at_30: i32;
  var gy_18: f32;
  var iy_23: i32;
  var fy_28: f32;
  var at_31: i32;
  var ny_2: f32;
  var one_4: f32;
  var nx_2: f32;
  var ny_3: f32;
  var v1188: f32;
  var v1190: f32;
  var v1191: f32;
  var v1192: f32;
  var bx_13: f32;
  var by_13: f32;
  var fx_29: f32;
  var fy_29: f32;
  var fx_30: f32;
  var fy_30: f32;
  var ix_24: i32;
  var iy_24: i32;
  var ix_off_5: i32;
  var iy_off_11: i32;
  var h_56: i32;
  var h_57: i32;
  var v1213: f32;
  var v1215: i32;
  var h_58: i32;
  var h_59: i32;
  var v1225: f32;
  var v1227: i32;
  var h_60: i32;
  var h_61: i32;
  var v1234: f32;
  var h_62: i32;
  var h_63: i32;
  var grain_1: f32;
  var max_20: f32;
  var fine: f32;
  var max_21: f32;
  var max_22: f32;
  var max_23: f32;
  var green: f32;
  var at_32: i32;
  var a_26: f32;
  var b_26: f32;
  var road: f32;
  var curb: f32;
  var v1326: f32;
  var max_24: f32;
  var v1331: f32;
  var v1332: f32;
  var v1334: f32;
  var v1347: f32;
  var v1348: f32;
  var v1350: f32;
  var slab: f32;
  var h_64: i32;
  var h_65: i32;
  var stone: f32;
  var v1387: f32;
  var v1388: f32;
  var v1392: f32;
  var v1393: f32;
  var v1397: f32;
  var h_66: i32;
  var h_67: i32;
  var tar: f32;
  var v1420: f32;
  var v1423: f32;
  var v1428: f32;
  var max_25: f32;
  var line: f32;
  var v1467: f32;
  var v1470: f32;
  var v1474: f32;
  var v1477: f32;
  var v1486: f32;
  var v1490: f32;
  var v1493: f32;
  var v1497: f32;
  var v1500: f32;
  var v1502: f32;
  var bx_14: f32;
  var by_14: f32;
  var fx_31: f32;
  var fy_31: f32;
  var fx_32: f32;
  var fy_32: f32;
  var ix_25: i32;
  var iy_25: i32;
  var ix_off_6: i32;
  var iy_off_12: i32;
  var h_68: i32;
  var h_69: i32;
  var v1517: f32;
  var v1519: i32;
  var h_70: i32;
  var h_71: i32;
  var v1529: f32;
  var v1531: i32;
  var h_72: i32;
  var h_73: i32;
  var v1538: f32;
  var h_74: i32;
  var h_75: i32;
  var grass: f32;
  var v1568: f32;
  var row: f32;
  var v1571: f32;
  var sett: f32;
  var v1576: f32;
  var v1591: f32;
  var joint: f32;
  var h_76: i32;
  var h_77: i32;
  var mud: f32;
  var v1629: f32;
  var v1633: f32;
  var v1636: f32;
  var v1640: f32;
  var v1645: f32;
  var v1650: f32;
  var wet: f32;
  var v1654: f32;
  var v1661: f32;
  var v1667: f32;
  var v1675: f32;
  var v1677: f32;
  var bx_15: f32;
  var by_15: f32;
  var fx_33: f32;
  var fy_33: f32;
  var fx_34: f32;
  var fy_34: f32;
  var ix_26: i32;
  var iy_26: i32;
  var ix_off_7: i32;
  var iy_off_13: i32;
  var h_78: i32;
  var h_79: i32;
  var v1692: f32;
  var v1694: i32;
  var h_80: i32;
  var h_81: i32;
  var v1704: f32;
  var v1706: i32;
  var h_82: i32;
  var h_83: i32;
  var v1713: f32;
  var h_84: i32;
  var h_85: i32;
  var max_26: f32;
  var v1735: f32;
  var puddle: f32;
  var v1736: f32;
  var max_27: f32;
  var v1755: f32;
  var v1757: f32;
  var bx_16: f32;
  var by_16: f32;
  var fx_35: f32;
  var fy_35: f32;
  var fx_36: f32;
  var fy_36: f32;
  var ix_27: i32;
  var iy_27: i32;
  var ix_off_8: i32;
  var iy_off_14: i32;
  var h_86: i32;
  var h_87: i32;
  var v1772: f32;
  var v1774: i32;
  var h_88: i32;
  var h_89: i32;
  var v1784: f32;
  var v1786: i32;
  var h_90: i32;
  var h_91: i32;
  var v1793: f32;
  var h_92: i32;
  var h_93: i32;
  var v1808: f32;
  var v1809: f32;
  var bx_17: f32;
  var by_17: f32;
  var fx_37: f32;
  var fy_37: f32;
  var fx_38: f32;
  var fy_38: f32;
  var ix_28: i32;
  var iy_28: i32;
  var ix_off_9: i32;
  var iy_off_15: i32;
  var h_94: i32;
  var h_95: i32;
  var v1824: f32;
  var v1826: i32;
  var h_96: i32;
  var h_97: i32;
  var v1836: f32;
  var v1838: i32;
  var h_98: i32;
  var h_99: i32;
  var v1845: f32;
  var h_100: i32;
  var h_101: i32;
  var max_28: f32;
  var damp: f32;
  var v1871: f32;
  var r_5: f32;
  var g_3: f32;
  var b_27: f32;
  var mirror: f32;
  var v1891: f32;
  var v1893: f32;
  var bx_18: f32;
  var by_18: f32;
  var fx_39: f32;
  var fy_39: f32;
  var fx_40: f32;
  var fy_40: f32;
  var ix_29: i32;
  var iy_29: i32;
  var ix_off_10: i32;
  var iy_off_16: i32;
  var h_102: i32;
  var h_103: i32;
  var v1908: f32;
  var v1910: i32;
  var h_104: i32;
  var h_105: i32;
  var v1920: f32;
  var v1922: i32;
  var h_106: i32;
  var h_107: i32;
  var v1929: f32;
  var h_108: i32;
  var h_109: i32;
  var v1946: f32;
  var v1948: f32;
  var bx_19: f32;
  var by_19: f32;
  var fx_41: f32;
  var fy_41: f32;
  var fx_42: f32;
  var fy_42: f32;
  var ix_30: i32;
  var iy_30: i32;
  var ix_off_11: i32;
  var iy_off_17: i32;
  var h_110: i32;
  var h_111: i32;
  var v1963: f32;
  var v1965: i32;
  var h_112: i32;
  var h_113: i32;
  var v1975: f32;
  var v1977: i32;
  var h_114: i32;
  var h_115: i32;
  var v1984: f32;
  var h_116: i32;
  var h_117: i32;
  var nx_3: f32;
  var ny_4: f32;
  var nz: f32;
  var a_27: f32;
  var b_28: f32;
  var v2029: i32;
  var h_118: i32;
  var h_119: i32;
  var v2048: f32;
  var h_120: i32;
  var h_121: i32;
  var then: i32;
  var plan: i32;
  var r0: i32;
  var max_29: f32;
  var v2087: f32;
  var year_2: f32;
  var step_4: f32;
  var came_2: f32;
  var v2092: bool;
  var v4531: f32;
  var max_30: f32;
  var v4542: f32;
  var max_31: f32;
  var v4553: f32;
  var max_32: f32;
  var is_24: f32;
  var above_2: f32;
  var name: i32;
  var plot: f32;
  var look: i32;
  var v4582: bool;
  var forms_val_4: f32;
  var two: i32;
  var v4584: f32;
  var six: i32;
  var is_25: i32;
  var v4594: bool;
  var is_26: i32;
  var is_27: i32;
  var is_28: i32;
  var skin: i32;
  var skin_1: i32;
  var skin_2: i32;
  var w_4: i32;
  var ax_7: f32;
  var ay_7: f32;
  var bx_20: f32;
  var by_20: f32;
  var size: f32;
  var one_5: f32;
  var nx_4: f32;
  var ny_5: f32;
  var ny_6: f32;
  var nx_5: f32;
  var run: f32;
  var forms_val_5: f32;
  var v2143: f32;
  var v2144: f32;
  var u_4: f32;
  var v_4: f32;
  var eaves: f32;
  var facing: f32;
  var v2161: bool;
  var r_6: i32;
  var max_33: f32;
  var v2174: f32;
  var year_3: f32;
  var step_5: f32;
  var came_3: f32;
  var v4607: f32;
  var max_34: f32;
  var v4618: f32;
  var max_35: f32;
  var v4629: f32;
  var max_36: f32;
  var is_29: f32;
  var steep_6: f32;
  var v7307: i32;
  var k_10: i32;
  var h_122: f32;
  var v4651: f32;
  var v4653: f32;
  var steep_7: f32;
  var forms_val_6: f32;
  var cos_4: f32;
  var sin_4: f32;
  var u_5: f32;
  var v_5: f32;
  var v7336: f32;
  var v7340: f32;
  var forms_val_7: f32;
  var v7344: f32;
  var v7347: f32;
  var h_123: f32;
  var step_6: f32;
  var bay: f32;
  var blank: i32;
  var leaning: i32;
  var v2200: bool;
  var simple: i32;
  var forms_val_8: f32;
  var ends: f32;
  var floor_4: f32;
  var floors: f32;
  var max_37: f32;
  var many_4: f32;
  var bay_1: f32;
  var bays: f32;
  var before_7: f32;
  var v2265: f32;
  var v4667: f32;
  var along_4: f32;
  var v2267: bool;
  var v2269: f32;
  var v2275: f32;
  var v2280: f32;
  var bx_21: f32;
  var by_21: f32;
  var fx_43: f32;
  var fy_43: f32;
  var fx_44: f32;
  var fy_44: f32;
  var ix_31: i32;
  var iy_31: i32;
  var ix_off_12: i32;
  var iy_off_18: i32;
  var h_124: i32;
  var h_125: i32;
  var v2300: f32;
  var v2302: i32;
  var h_126: i32;
  var h_127: i32;
  var v2312: f32;
  var v2314: i32;
  var h_128: i32;
  var h_129: i32;
  var v2321: f32;
  var h_130: i32;
  var h_131: i32;
  var tone: f32;
  var r_7: f32;
  var g_4: f32;
  var b_29: f32;
  var max_38: f32;
  var near_2: f32;
  var row_1: f32;
  var floor_5: f32;
  var v4675: f32;
  var along_5: f32;
  var v4679: f32;
  var floor_6: f32;
  var v4694: f32;
  var joint_1: f32;
  var h_132: i32;
  var h_133: i32;
  var one_6: f32;
  var v4722: f32;
  var v4724: f32;
  var v4731: f32;
  var v4739: f32;
  var r_8: f32;
  var g_5: f32;
  var b_30: f32;
  var from_2: i32;
  var from_3: i32;
  var from_4: i32;
  var from_5: i32;
  var from_6: i32;
  var i_8: i32;
  var r_9: f32;
  var g_6: f32;
  var b_31: f32;
  var v4768: i32;
  var v4773: i32;
  var gx_19: f32;
  var gy_19: f32;
  var ix_32: i32;
  var iy_32: i32;
  var fx_45: f32;
  var fy_45: f32;
  var at_33: i32;
  var a_28: i32;
  var b_32: i32;
  var c: i32;
  var d_1: i32;
  var v4800: f32;
  var up_1: f32;
  var down: f32;
  var v4811: f32;
  var up_2: f32;
  var down_1: f32;
  var all_2: i32;
  var up_3: f32;
  var down_2: f32;
  var all_3: i32;
  var up_4: f32;
  var down_3: f32;
  var all_4: i32;
  var into: f32;
  var sunInto: f32;
  var sunSide: i32;
  var sunOut: f32;
  var v2363: f32;
  var v2366: f32;
  var v2372: f32;
  var v2376: f32;
  var v2377: f32;
  var v2381: f32;
  var v2382: f32;
  var wide_2: f32;
  var base: f32;
  var floor_7: f32;
  var crown: f32;
  var many_5: f32;
  var all_5: f32;
  var floors_1: f32;
  var even: f32;
  var whole: f32;
  var w_5: f32;
  var top: f32;
  var w_6: f32;
  var m_2: f32;
  var y_7: f32;
  var v4933: f32;
  var v4935: f32;
  var py_1: f32;
  var max_39: f32;
  var strong: f32;
  var size_1: i32;
  var dw: i32;
  var dh: i32;
  var walls_val: i32;
  var v4965: i32;
  var v4966: i32;
  var v4969: i32;
  var at_34: i32;
  var deep: f32;
  var stepX: f32;
  var stepY: f32;
  var steps: i32;
  var v4981: f32;
  var v4983: f32;
  var gx_20: f32;
  var v4989: f32;
  var v4990: f32;
  var gy_20: f32;
  var ix_33: i32;
  var iy_33: i32;
  var fx_46: f32;
  var fy_46: f32;
  var at_35: i32;
  var v5002: f32;
  var a_29: f32;
  var b_33: f32;
  var go_10: i32;
  var v5028: f32;
  var i_9: i32;
  var go_11: i32;
  var last_8: f32;
  var in_2: f32;
  var f: f32;
  var v5033: f32;
  var gx_21: f32;
  var gy_21: f32;
  var ix_34: i32;
  var iy_34: i32;
  var fx_47: f32;
  var fy_47: f32;
  var at_36: i32;
  var v5052: f32;
  var a_30: f32;
  var b_34: f32;
  var now_11: f32;
  var go_12: i32;
  var last_9: f32;
  var in_3: f32;
  var i_10: i32;
  var last_10: f32;
  var in_4: f32;
  var f_1: f32;
  var v5083: f32;
  var gx_22: f32;
  var gy_22: f32;
  var ix_35: i32;
  var iy_35: i32;
  var fx_48: f32;
  var fy_48: f32;
  var at_37: i32;
  var v5102: f32;
  var a_31: f32;
  var b_35: f32;
  var last_11: f32;
  var in_5: f32;
  var v5131: f32;
  var v5133: f32;
  var py_2: f32;
  var gx_23: f32;
  var gy_23: f32;
  var ix_36: i32;
  var iy_36: i32;
  var fx_49: f32;
  var fy_49: f32;
  var at_38: i32;
  var a_32: i32;
  var b_36: i32;
  var c_1: i32;
  var d_2: i32;
  var v5156: f32;
  var up_5: f32;
  var down_4: f32;
  var v5167: f32;
  var up_6: f32;
  var down_5: f32;
  var all_6: i32;
  var up_7: f32;
  var down_6: f32;
  var all_7: i32;
  var up_8: f32;
  var down_7: f32;
  var all_8: i32;
  var stands: f32;
  var v5243: f32;
  var sideways: f32;
  var v5248: f32;
  var upward: f32;
  var away: f32;
  var v5264: f32;
  var colorX: f32;
  var colorY: f32;
  var open: f32;
  var turned: f32;
  var v5285: f32;
  var f_2: f32;
  var v5292: f32;
  var gx_24: f32;
  var gy_24: f32;
  var ix_37: i32;
  var iy_37: i32;
  var fx_50: f32;
  var fy_50: f32;
  var at_39: i32;
  var v5313: f32;
  var a_33: f32;
  var b_37: f32;
  var above_3: f32;
  var sun: f32;
  var f_3: f32;
  var v5349: f32;
  var gx_25: f32;
  var gy_25: f32;
  var ix_38: i32;
  var iy_38: i32;
  var fx_51: f32;
  var fy_51: f32;
  var at_40: i32;
  var v5370: f32;
  var a_34: f32;
  var b_38: f32;
  var above_4: f32;
  var sun_1: f32;
  var f_4: f32;
  var v5404: f32;
  var gx_26: f32;
  var gy_26: f32;
  var ix_39: i32;
  var iy_39: i32;
  var fx_52: f32;
  var fy_52: f32;
  var at_41: i32;
  var v5425: f32;
  var a_35: f32;
  var b_39: f32;
  var above_5: f32;
  var sun_2: f32;
  var f_5: f32;
  var v5460: f32;
  var gx_27: f32;
  var gy_27: f32;
  var ix_40: i32;
  var iy_40: i32;
  var fx_53: f32;
  var fy_53: f32;
  var at_42: i32;
  var v5481: f32;
  var a_36: f32;
  var b_40: f32;
  var above_6: f32;
  var sun_3: f32;
  var f_6: f32;
  var v5516: f32;
  var gx_28: f32;
  var gy_28: f32;
  var ix_41: i32;
  var iy_41: i32;
  var fx_54: f32;
  var fy_54: f32;
  var at_43: i32;
  var v5537: f32;
  var a_37: f32;
  var b_41: f32;
  var above_7: f32;
  var sun_4: f32;
  var v5571: f32;
  var gx_29: f32;
  var gy_29: f32;
  var ix_42: i32;
  var iy_42: i32;
  var fx_55: f32;
  var fy_55: f32;
  var at_44: i32;
  var v5592: f32;
  var a_38: f32;
  var b_42: f32;
  var above_8: f32;
  var sun_5: f32;
  var sun_6: f32;
  var open_1: f32;
  var turned_1: f32;
  var colorX_1: f32;
  var colorY_1: f32;
  var level: f32;
  var l: i32;
  var i_11: i32;
  var from_7: i32;
  var v5648: i32;
  var v5650: i32;
  var v5651: f32;
  var gx_30: f32;
  var v5657: f32;
  var gy_30: f32;
  var ix_43: i32;
  var iy_43: i32;
  var fx_56: f32;
  var fy_56: f32;
  var at_45: i32;
  var a_39: i32;
  var b_43: i32;
  var c_2: i32;
  var d_3: i32;
  var v5675: f32;
  var up_9: f32;
  var down_8: f32;
  var v5686: f32;
  var up_10: f32;
  var down_9: f32;
  var all_9: i32;
  var up_11: f32;
  var down_10: f32;
  var all_10: i32;
  var up_12: f32;
  var down_11: f32;
  var all_11: i32;
  var v5760: i32;
  var v5761: i32;
  var v5763: f32;
  var gx_31: f32;
  var v5768: f32;
  var gy_31: f32;
  var ix_44: i32;
  var iy_44: i32;
  var fx_57: f32;
  var fy_57: f32;
  var at_46: i32;
  var a_40: i32;
  var b_44: i32;
  var c_3: i32;
  var d_4: i32;
  var v5786: f32;
  var up_13: f32;
  var down_12: f32;
  var v5797: f32;
  var up_14: f32;
  var down_13: f32;
  var all_12: i32;
  var up_15: f32;
  var down_14: f32;
  var all_13: i32;
  var up_16: f32;
  var down_15: f32;
  var all_14: i32;
  var f_7: f32;
  var v5872: f32;
  var is_30: i32;
  var is_31: i32;
  var turned_2: i32;
  var side: f32;
  var color: i32;
  var sunny: f32;
  var leanX: f32;
  var leanY: f32;
  var leanZ: f32;
  var open_2: f32;
  var v2404: f32;
  var v2406: f32;
  var tone_1: f32;
  var v2408: bool;
  var v2410: f32;
  var row_2: f32;
  var v2411: f32;
  var v2428: f32;
  var v2432: f32;
  var floor_8: f32;
  var v2434: f32;
  var seam: f32;
  var max_40: f32;
  var h_134: i32;
  var h_135: i32;
  var tone_2: f32;
  var max_41: f32;
  var v2500: f32;
  var v2501: f32;
  var bx_22: f32;
  var by_22: f32;
  var fx_58: f32;
  var fy_58: f32;
  var fx_59: f32;
  var fy_59: f32;
  var ix_45: i32;
  var iy_45: i32;
  var ix_off_13: i32;
  var iy_off_19: i32;
  var h_136: i32;
  var h_137: i32;
  var v2521: f32;
  var v2523: i32;
  var h_138: i32;
  var h_139: i32;
  var v2533: f32;
  var v2535: i32;
  var h_140: i32;
  var h_141: i32;
  var v2542: f32;
  var h_142: i32;
  var h_143: i32;
  var tone_3: f32;
  var v_6: f32;
  var lr: f32;
  var v_7: f32;
  var lg: f32;
  var v_8: f32;
  var lb: f32;
  var lr_1: f32;
  var lg_1: f32;
  var lb_1: f32;
  var pane: f32;
  var max_42: f32;
  var mirror_1: f32;
  var v2602: f32;
  var base_1: f32;
  var bay_2: f32;
  var story: i32;
  var h_144: i32;
  var h_145: i32;
  var v7370: f32;
  var v7373: f32;
  var v7377: f32;
  var v7382: f32;
  var rx: f32;
  var ry: f32;
  var steep_8: f32;
  var v5925: i32;
  var k_11: i32;
  var side_1: i32;
  var steep_9: f32;
  var forms_val_9: f32;
  var cos_5: f32;
  var sin_5: f32;
  var u_6: f32;
  var v_9: f32;
  var v5950: f32;
  var v5954: f32;
  var forms_val_10: f32;
  var v5958: f32;
  var v5961: f32;
  var h_146: f32;
  var steep_10: f32;
  var forms_val_11: f32;
  var cos_6: f32;
  var sin_6: f32;
  var u_7: f32;
  var v_10: f32;
  var v7402: f32;
  var v7406: f32;
  var forms_val_12: f32;
  var v7410: f32;
  var v7413: f32;
  var h_147: f32;
  var side_2: i32;
  var v2623: f32;
  var steep_11: f32;
  var h_148: f32;
  var cos_7: f32;
  var sin_7: f32;
  var u_8: f32;
  var v_11: f32;
  var v5976: f32;
  var v5981: f32;
  var v5983: f32;
  var v5986: f32;
  var v5989: f32;
  var h_149: f32;
  var nx_6: f32;
  var steep_12: f32;
  var h_150: f32;
  var cos_8: f32;
  var sin_8: f32;
  var u_9: f32;
  var v_12: f32;
  var v7427: f32;
  var v7432: f32;
  var v7434: f32;
  var v7437: f32;
  var v7440: f32;
  var h_151: f32;
  var ny_7: f32;
  var one_7: f32;
  var nx_7: f32;
  var ny_8: f32;
  var tone_4: f32;
  var slate: f32;
  var v2636: f32;
  var v2638: f32;
  var bx_23: f32;
  var by_23: f32;
  var fx_60: f32;
  var fy_60: f32;
  var fx_61: f32;
  var fy_61: f32;
  var ix_46: i32;
  var iy_46: i32;
  var ix_off_14: i32;
  var iy_off_20: i32;
  var h_152: i32;
  var h_153: i32;
  var v2658: f32;
  var v2660: i32;
  var h_154: i32;
  var h_155: i32;
  var v2670: f32;
  var v2672: i32;
  var h_156: i32;
  var h_157: i32;
  var v2679: f32;
  var h_158: i32;
  var h_159: i32;
  var max_43: f32;
  var v2710: f32;
  var v2712: f32;
  var bx_24: f32;
  var by_24: f32;
  var fx_62: f32;
  var fy_62: f32;
  var fx_63: f32;
  var fy_63: f32;
  var ix_47: i32;
  var iy_47: i32;
  var ix_off_15: i32;
  var iy_off_21: i32;
  var h_160: i32;
  var h_161: i32;
  var v2727: f32;
  var v2729: i32;
  var h_162: i32;
  var h_163: i32;
  var v2739: f32;
  var v2741: i32;
  var h_164: i32;
  var h_165: i32;
  var v2748: f32;
  var h_166: i32;
  var h_167: i32;
  var tone_5: f32;
  var cell_2: i32;
  var what_4: i32;
  var at_47: i32;
  var many_6: i32;
  var steep_13: f32;
  var v8220: i32;
  var k_12: i32;
  var h_168: f32;
  var v7449: f32;
  var v7451: f32;
  var steep_14: f32;
  var forms_val_13: f32;
  var cos_9: f32;
  var sin_9: f32;
  var u_10: f32;
  var v_13: f32;
  var v8236: f32;
  var v8240: f32;
  var forms_val_14: f32;
  var v8244: f32;
  var v8247: f32;
  var h_169: f32;
  var v7454: i32;
  var v7455: f32;
  var i_12: i32;
  var d_5: f32;
  var one_8: i32;
  var pair_2: i32;
  var other: i32;
  var r_10: i32;
  var steep_15: f32;
  var v8249: i32;
  var k_13: i32;
  var h_170: f32;
  var v7458: f32;
  var v7460: f32;
  var steep_16: f32;
  var forms_val_15: f32;
  var cos_10: f32;
  var sin_10: f32;
  var u_11: f32;
  var v_14: f32;
  var v8278: f32;
  var v8282: f32;
  var forms_val_16: f32;
  var v8286: f32;
  var v8289: f32;
  var h_171: f32;
  var w_7: i32;
  var ax_8: f32;
  var ay_8: f32;
  var bx_25: f32;
  var by_25: f32;
  var max_44: f32;
  var v6043: f32;
  var v6046: f32;
  var d_6: f32;
  var d_7: f32;
  var max_45: f32;
  var stone_1: f32;
  var row_3: f32;
  var max_46: f32;
  var close: f32;
  var floor_9: f32;
  var v2808: f32;
  var one2: i32;
  var h_172: i32;
  var h_173: i32;
  var max_47: f32;
  var tone_6: f32;
  var v2850: f32;
  var v2852: f32;
  var bx_26: f32;
  var by_26: f32;
  var fx_64: f32;
  var fy_64: f32;
  var fx_65: f32;
  var fy_65: f32;
  var ix_48: i32;
  var iy_48: i32;
  var ix_off_16: i32;
  var iy_off_22: i32;
  var h_174: i32;
  var h_175: i32;
  var v2867: f32;
  var v2869: i32;
  var h_176: i32;
  var h_177: i32;
  var v2879: f32;
  var v2881: i32;
  var h_178: i32;
  var h_179: i32;
  var v2888: f32;
  var h_180: i32;
  var h_181: i32;
  var tone_7: f32;
  var lr_2: f32;
  var lg_2: f32;
  var v2906: f32;
  var wallish: f32;
  var lr_3: f32;
  var lg_3: f32;
  var lb_2: f32;
  var nx_8: f32;
  var ny_9: f32;
  var nz_1: f32;
  var sunny_1: f32;
  var leanX_1: f32;
  var leanY_1: f32;
  var leanZ_1: f32;
  var open_3: f32;
  var mirror_2: f32;
  var shine_1: f32;
  var v2911: f32;
  var v2916: f32;
  var v2924: f32;
  var v2931: f32;
  var r_11: f32;
  var g_7: f32;
  var b_45: f32;
  var red: f32;
  var nx_9: f32;
  var ny_10: f32;
  var nz_2: f32;
  var sunny_2: f32;
  var leanX_2: f32;
  var leanY_2: f32;
  var leanZ_2: f32;
  var wallish_1: f32;
  var open_4: f32;
  var mirror_3: f32;
  var r_12: f32;
  var g_8: f32;
  var b_46: f32;
  var shine_2: f32;
  var cx_1: f32;
  var cy_1: f32;
  var v2961: f32;
  var gx_32: f32;
  var gy_32: f32;
  var ix_49: i32;
  var iy_49: i32;
  var fx_66: f32;
  var fy_66: f32;
  var iy_off_23: i32;
  var at_48: i32;
  var v2973: f32;
  var v2980: f32;
  var v2992: f32;
  var v2994: i32;
  var at_49: i32;
  var v3021: i32;
  var high_7: f32;
  var mx_6: f32;
  var my_6: f32;
  var k_14: i32;
  var is_32: i32;
  var v7539: bool;
  var v8362: f32;
  var v8371: f32;
  var is_33: i32;
  var v6075: f32;
  var v6076: f32;
  var gx_33: f32;
  var ix_50: i32;
  var fx_67: f32;
  var at_50: i32;
  var v6082: f32;
  var v6100: f32;
  var at_51: i32;
  var high_8: f32;
  var mx_7: f32;
  var my_7: f32;
  var k_15: i32;
  var is_34: i32;
  var v8356: bool;
  var v8671: f32;
  var v8680: f32;
  var is_35: i32;
  var v7472: f32;
  var nx_10: f32;
  var v7475: f32;
  var gx_34: f32;
  var gy_33: f32;
  var ix_51: i32;
  var iy_50: i32;
  var fx_68: f32;
  var fy_67: f32;
  var iy_off_24: i32;
  var at_52: i32;
  var v7485: f32;
  var v7492: f32;
  var v7504: f32;
  var at_53: i32;
  var max_48: i32;
  var high_9: f32;
  var mx_8: f32;
  var my_8: f32;
  var k_16: i32;
  var is_36: i32;
  var v8665: bool;
  var v8808: f32;
  var v8817: f32;
  var is_37: i32;
  var v8298: f32;
  var v8299: f32;
  var gy_34: f32;
  var iy_51: i32;
  var fy_68: f32;
  var iy_off_25: i32;
  var at_54: i32;
  var v8312: f32;
  var v8324: f32;
  var at_55: i32;
  var high_10: f32;
  var mx_9: f32;
  var my_9: f32;
  var k_17: i32;
  var is_38: i32;
  var v8802: bool;
  var v8858: f32;
  var v8867: f32;
  var is_39: i32;
  var v8660: f32;
  var ny_11: f32;
  var inX: f32;
  var inY: f32;
  var house: i32;
  var at_56: i32;
  var v3078: bool;
  var sideX: f32;
  var sideY: f32;
  var east: i32;
  var v3093: bool;
  var nx_11: f32;
  var ny_12: f32;
  var nz_3: f32;
  var nx_12: f32;
  var ny_13: f32;
  var one_9: f32;
  var nx_13: f32;
  var ny_14: f32;
  var nz_4: f32;
  var k_18: i32;
  var white_3: f32;
  var all_15: f32;
  var v6128: bool;
  var is_40: f32;
  var v6133: i32;
  var v6137: i32;
  var at_57: i32;
  var a_41: f32;
  var b_47: f32;
  var v6171: f32;
  var v6177: f32;
  var white_4: f32;
  var all_16: f32;
  var v6182: f32;
  var v6186: f32;
  var v6191: f32;
  var at_58: i32;
  var a_42: f32;
  var b_48: f32;
  var v6225: f32;
  var v6226: f32;
  var v6238: f32;
  var v6243: f32;
  var a_43: f32;
  var b_49: f32;
  var v6267: f32;
  var v6268: f32;
  var v6278: f32;
  var v6282: f32;
  var a_44: f32;
  var b_50: f32;
  var v6302: f32;
  var v6303: f32;
  var v6313: f32;
  var h_182: i32;
  var h_183: i32;
  var v3102: f32;
  var nx_14: f32;
  var ny_15: f32;
  var nz_5: f32;
  var sunny_3: f32;
  var leanX_3: f32;
  var leanY_3: f32;
  var leanZ_3: f32;
  var kind_2: i32;
  var wallish_2: f32;
  var floor_10: f32;
  var now_12: f32;
  var open_5: f32;
  var real_1: f32;
  var mirror_4: f32;
  var r_13: f32;
  var g_9: f32;
  var b_51: f32;
  var shine_3: f32;
  var sun_7: f32;
  var sun_8: f32;
  var lift: f32;
  var v3129: f32;
  var v3131: f32;
  var v3134: f32;
  var v3137: bool;
  var world_2: i32;
  var cells_2: i32;
  var smalls_2: i32;
  var bigs_2: i32;
  var here_2: i32;
  var reach_2: f32;
  var most_1: f32;
  var v6348: bool;
  var v8382: f32;
  var v7543: f32;
  var v8688: f32;
  var v8377: f32;
  var left_7: f32;
  var up_17: f32;
  var wide_3: f32;
  var v6357: f32;
  var v6358: f32;
  var v6359: bool;
  var i_13: i32;
  var state_10: i32;
  var t_11: f32;
  var found_16: f32;
  var x_7: f32;
  var y_8: f32;
  var z_7: f32;
  var bx_27: f32;
  var by_27: f32;
  var tx_6: f32;
  var ty_6: f32;
  var v7556: f32;
  var low_6: f32;
  var v7559: i32;
  var v7560: i32;
  var v7563: i32;
  var v7564: i32;
  var bx_28: f32;
  var by_28: f32;
  var tx_7: f32;
  var ty_7: f32;
  var v7581: f32;
  var low_7: f32;
  var v7584: i32;
  var v7587: i32;
  var floor_11: f32;
  var floor_12: f32;
  var tx_8: f32;
  var ty_8: f32;
  var v7604: f32;
  var v7606: f32;
  var low_8: f32;
  var cell_3: i32;
  var gx_35: f32;
  var gy_35: f32;
  var ix_52: i32;
  var iy_52: i32;
  var fx_69: f32;
  var fy_69: f32;
  var at_59: i32;
  var v6397: f32;
  var a_45: f32;
  var gx_36: f32;
  var gy_36: f32;
  var ix_53: i32;
  var iy_53: i32;
  var fx_70: f32;
  var fy_70: f32;
  var at_60: i32;
  var v6431: f32;
  var b_52: f32;
  var best_14: f32;
  var best_15: f32;
  var layer_4: i32;
  var v6459: f32;
  var layer_5: i32;
  var best_16: f32;
  var v6460: i32;
  var v7625: i32;
  var what_5: i32;
  var v7627: bool;
  var what_6: i32;
  var at_61: i32;
  var many_7: i32;
  var v8397: i32;
  var mx_10: f32;
  var v8400: i32;
  var my_10: f32;
  var dx_5: f32;
  var dy_5: f32;
  var v8403: i32;
  var i_14: i32;
  var last_12: f32;
  var is_41: i32;
  var wall_7: i32;
  var w_8: i32;
  var ax_9: f32;
  var ay_9: f32;
  var bx_29: f32;
  var by_29: f32;
  var turn_5: f32;
  var v8421: f32;
  var v8423: f32;
  var s_6: f32;
  var along_6: f32;
  var v8435: i32;
  var v8437: i32;
  var last_13: f32;
  var is_42: i32;
  var is_43: i32;
  var now_13: i32;
  var at_62: i32;
  var many_8: i32;
  var v7635: i32;
  var v7636: bool;
  var v7637: bool;
  var v7638: bool;
  var v7639: bool;
  var v7640: bool;
  var step_7: i32;
  var go_13: i32;
  var a_46: f32;
  var wall_8: i32;
  var now_14: i32;
  var before_8: i32;
  var found_17: f32;
  var i_15: i32;
  var next_4: f32;
  var through_4: i32;
  var left_8: i32;
  var one_10: i32;
  var w_9: i32;
  var ax_10: f32;
  var ay_10: f32;
  var bx_30: f32;
  var by_30: f32;
  var turn_6: f32;
  var s_7: f32;
  var along_7: f32;
  var left_9: i32;
  var next_5: f32;
  var through_5: i32;
  var left_10: i32;
  var r_14: i32;
  var max_49: f32;
  var v7706: f32;
  var year_4: f32;
  var step_8: f32;
  var came_4: f32;
  var v8443: f32;
  var max_50: f32;
  var v8454: f32;
  var max_51: f32;
  var v8464: f32;
  var max_52: f32;
  var is_44: f32;
  var x_8: f32;
  var y_9: f32;
  var z_8: f32;
  var steep_17: f32;
  var v8695: i32;
  var k_19: i32;
  var b_53: f32;
  var a_47: f32;
  var steep_18: f32;
  var forms_val_17: f32;
  var cos_11: f32;
  var sin_11: f32;
  var u_12: f32;
  var v_15: f32;
  var v8720: f32;
  var v8724: f32;
  var forms_val_18: f32;
  var v8728: f32;
  var v8731: f32;
  var h_184: f32;
  var above_9: f32;
  var steep_19: f32;
  var h_185: f32;
  var cos_12: f32;
  var sin_12: f32;
  var u_13: f32;
  var v_16: f32;
  var v8836: f32;
  var v8841: f32;
  var v8843: f32;
  var v8846: f32;
  var v8849: f32;
  var h_186: f32;
  var rise_2: f32;
  var b_54: f32;
  var b_55: f32;
  var a_48: f32;
  var v8490: f32;
  var v7729: f32;
  var found_18: f32;
  var go_14: i32;
  var go_15: i32;
  var found_19: f32;
  var pair_3: i32;
  var v7735: bool;
  var v7736: i32;
  var now_15: i32;
  var v7739: i32;
  var before_9: i32;
  var go_16: i32;
  var go_17: i32;
  var a_49: f32;
  var wall_9: i32;
  var now_16: i32;
  var before_10: i32;
  var found_20: f32;
  var best_17: f32;
  var thing_4: i32;
  var j_2: i32;
  var best_18: f32;
  var s_8: f32;
  var v6485: i32;
  var v6487: f32;
  var v6489: f32;
  var v6493: f32;
  var v6494: bool;
  var from_8: i32;
  var thing_5: i32;
  var gx_37: f32;
  var gy_37: f32;
  var ix_54: i32;
  var iy_54: i32;
  var fx_71: f32;
  var fy_71: f32;
  var at_63: i32;
  var v7767: f32;
  var a_50: f32;
  var b_56: f32;
  var v7791: f32;
  var max_53: f32;
  var v7809: f32;
  var high_11: f32;
  var gx_38: f32;
  var gy_38: f32;
  var ix_55: i32;
  var iy_55: i32;
  var fx_72: f32;
  var fy_72: f32;
  var at_64: i32;
  var v7832: f32;
  var a_51: f32;
  var b_57: f32;
  var d_8: f32;
  var round_2: f32;
  var is_45: i32;
  var h_187: i32;
  var h_188: i32;
  var h_189: i32;
  var h_190: i32;
  var is_46: i32;
  var is_47: i32;
  var best_19: f32;
  var best_20: f32;
  var out_4: f32;
  var state_11: i32;
  var found_21: f32;
  var state_12: i32;
  var t_12: f32;
  var found_22: f32;
  var v6501: f32;
  var sun_9: f32;
  var v3140: bool;
  var gx_39: f32;
  var gy_39: f32;
  var ix_56: i32;
  var iy_56: i32;
  var fx_73: f32;
  var fy_73: f32;
  var iy_off_26: i32;
  var at_65: i32;
  var v3164: f32;
  var a_52: f32;
  var b_58: f32;
  var v3184: f32;
  var k_20: i32;
  var d_9: f32;
  var v6508: bool;
  var v7931: i32;
  var v7935: i32;
  var at_66: i32;
  var a_53: f32;
  var b_59: f32;
  var d_10: f32;
  var at_67: i32;
  var a_54: f32;
  var b_60: f32;
  var d_11: f32;
  var a_55: f32;
  var b_61: f32;
  var d_12: f32;
  var a_56: f32;
  var b_62: f32;
  var d_13: f32;
  var away_1: f32;
  var dim: f32;
  var sun_10: f32;
  var v3216: f32;
  var v3221: f32;
  var v3225: f32;
  var sky: f32;
  var v3227: f32;
  var sky_1: f32;
  var haze: f32;
  var v3232: bool;
  var max_54: f32;
  var found_23: f32;
  var gives: f32;
  var long1_: f32;
  var sky_2: f32;
  var matteR_1: f32;
  var matteG_1: f32;
  var matteB_1: f32;
  var faces_1: f32;
  var v3283: f32;
  var r_15: f32;
  var v3296: f32;
  var v3298: f32;
  var g_10: f32;
  var v3307: f32;
  var b_63: f32;
  var v3324: f32;
  var v3325: f32;
  var lamp: f32;
  var r_16: f32;
  var g_11: f32;
  var b_64: f32;
  var v3347: f32;
  var v3350: f32;
  var v3353: f32;
  var mirror_5: f32;
  var r_17: f32;
  var g_12: f32;
  var b_65: f32;
  var nx_15: f32;
  var ny_16: f32;
  var nz_6: f32;
  var matteR_2: f32;
  var matteG_2: f32;
  var matteB_2: f32;
  var first_1: f32;
  var faces_2: f32;
  var keep: f32;
  var allR_1: f32;
  var allG_1: f32;
  var allB_1: f32;
  var share_1: f32;
  var back: f32;
  var ox_2: f32;
  var oy_2: f32;
  var dx_6: f32;
  var dy_6: f32;
  var oz_2: f32;
  var dz_3: f32;
  var way_1: f32;
  var painted: f32;
  var ax_11: f32;
  var ay_11: f32;
  var dx_7: f32;
  var dy_7: f32;
  var dz_4: f32;
  var toward_1: f32;
  var u_14: f32;
  var v_17: f32;
  var gx_40: f32;
  var gy_40: f32;
  var ix_57: i32;
  var iy_57: i32;
  var fx_74: f32;
  var fy_74: f32;
  var at_68: i32;
  var v3446: f32;
  var a_57: f32;
  var b_66: f32;
  var v3469: f32;
  var v3474: f32;
  var a_58: f32;
  var b_67: f32;
  var v3498: f32;
  var a_59: f32;
  var b_68: f32;
  var v3518: f32;
  var v3519: f32;
  var allR_2: f32;
  var allG_2: f32;
  var allB_2: f32;
  var matteR_3: f32;
  var matteG_3: f32;
  var matteB_3: f32;
  var v3545: f32;
  var v3548: f32;
  var v3551: f32;
  var v3555: f32;
  var v3556: f32;
  var matteR_4: f32;
  var matteG_4: f32;
  var matteB_4: f32;
  var first_2: f32;
  var allR_3: f32;
  var allG_3: f32;
  var allB_3: f32;
  var first_3: f32;
  var matteR_5: f32;
  var matteG_5: f32;
  var matteB_5: f32;
  var jump: i32 = 0i;
  turn = i32(tc_thread[0] + tc_args[0][3]);  // City.java:905
  wide = tc_f2i(view[33u]);  // City.java:906
  tall = tc_f2i(view[34u]);  // City.java:907
  square = turn / 64i;  // City.java:908
  v8 = wide / 8i;  // City.java:909
  v9 = square / v8;  // City.java:909
  v11 = turn % 64i;  // City.java:909
  v12 = v11 / 8i;  // City.java:909
  v15 = wide / 8i;  // City.java:909
  v16 = square % v15;  // City.java:909
  v19 = turn % 8i;  // City.java:909
  id = ((((v9 * 8i) + v12) * wide) + (v16 * 8i)) + v19;  // City.java:909
  if (!(turn >= (wide * tall))) {
    ox = view[0u];  // City.java:911
    oy = view[1u];  // City.java:912
    oz = view[2u];  // City.java:913
    focal = view[12u];  // City.java:914
    v29 = id % wide;  // City.java:915
    px = (f32(v29) + 0.5f) + view[14u];  // City.java:915
    v36 = id / wide;  // City.java:916
    py = (f32(v36) + 0.5f) + view[15u];  // City.java:916
    sx = (px - (f32(wide) * 0.5f)) / focal;  // City.java:917
    sy = (((f32(tall) * 0.5f) + view[13u]) - py) / (focal * view[35u]);  // City.java:918
    dx = (view[9u] + (sx * view[3u])) + (sy * view[6u]);  // City.java:919
    dy = (view[10u] + (sx * view[4u])) + (sy * view[7u]);  // City.java:920
    dz = (view[11u] + (sx * view[5u])) + (sy * view[8u]);  // City.java:921
    one = inverseSqrt(((dx * dx) + (dy * dy)) + (dz * dz));  // City.java:922
    dx_1 = dx * one;  // City.java:923
    dy_1 = dy * one;  // City.java:924
    dz_1 = dz * one;  // City.java:925
    lx = view[22u];  // City.java:927
    ly = view[23u];  // City.java:928
    lz = view[24u];  // City.java:929
    night = view[25u];  // City.java:930
    built = view[30u];  // City.java:931
    lens = tc_f2i(view[26u]);  // City.java:934
    if (lens != 1i) {
      if (lens != 2i) {
        rim = 1000000.0f;
      } else {
        rim = sqrt(((px - view[27u]) * (px - view[27u])) + ((py - view[28u]) * (py - view[28u]))) - view[29u];  // City.java:939
      }
    } else {
      rim = view[27u] - px;  // City.java:937
    }
    switch (0i) {
    default: {
      v134 = lens <= 0i;  // City.java:941
      if (!v134) {
        if (!((tc_isnan(rim) || tc_isnan(0.0f)) || (rim >= 0.0f))) {
          t0 = 60i;
          break;
        }
      }
      t0 = 40i;
    }
    }
    switch (0i) {
    default: {
      reach = view[u32((t0 + 6i))];  // City.java:942
      day = view[u32((t0 + 8i))];  // City.java:943
      if (!((tc_isnan(view[u32((t0 + 5i))]) || tc_isnan(174.5f)) || (view[u32((t0 + 5i))] <= 174.5f))) {
        if (!((tc_isnan(view[u32((t0 + 5i))]) || tc_isnan(180.2f)) || (view[u32((t0 + 5i))] >= 180.2f))) {
          lights = 0.0f;
          break;
        }
      }
      lights = 1.0f;
    }
    }
    v152 = (tc_isnan(day) || tc_isnan(0.0f)) || (day <= 0.0f);  // City.java:963
    v154 = t0 != 40i;  // City.java:514
    smoke = built * (1.0f - day);  // City.java:989
    v161 = (-0.24000001f) * smoke;  // City.java:47
    v163 = 0.74f + v161;  // City.java:47
    v167 = v163 + ((0.6f - v163) * day);  // City.java:47
    v171 = 0.66f + ((-0.21000004f) * smoke);  // City.java:47
    v175 = v171 + ((0.68f - v171) * day);  // City.java:47
    v179 = 0.52f + ((-0.14999998f) * smoke);  // City.java:47
    v183 = v179 + ((0.76f - v179) * day);  // City.java:47
    v184 = 0.6f + v161;  // City.java:47
    v189 = (v184 + ((0.13f - v184) * day)) - v167;  // City.java:47
    v193 = 0.54f + ((-0.18f) * smoke);  // City.java:47
    v198 = (v193 + ((0.29f - v193) * day)) - v175;  // City.java:47
    v202 = 0.44f + ((-0.07999998f) * smoke);  // City.java:47
    v206 = (v202 + ((0.6f - v202) * day)) - v183;  // City.java:47
    max_ = tc_fmax(day, built);  // City.java:1000
    v211 = 0.42f + (0.46f * day);  // City.java:47
    v215 = 0.86f + (0.13999999f * day);  // City.java:47
    max_1 = tc_fmax(built, day);  // City.java:1007
    v217 = (tc_isnan(night) || tc_isnan(0.0f)) || (night <= 0.0f);  // City.java:1011
    v221 = v167 + ((0.16f - v167) * night);  // City.java:47
    v225 = v175 + ((0.12f - v175) * night);  // City.java:47
    v229 = v183 + ((0.14f - v183) * night);  // City.java:47
    v230 = t0 + 9i;  // City.java:652
    v231 = lights * night;  // City.java:1080
    shine = v231 * 0.02f;  // City.java:1080
    v233 = 1.0f - night;  // City.java:1135
    v234 = lx * 0.6f;  // City.java:1151
    ny = ly * 0.6f;  // City.java:1152
    v240 = tc_f2i(127.0f * tc_fmax(0.0f, tc_fmin(1.0f, 0.0f))) << 24u;  // City.java:663
    v242 = (tc_isnan(night) || tc_isnan(0.95f)) || (night >= 0.95f);  // City.java:1210
    v243 = (tc_isnan(built) || tc_isnan(1.0f)) || (built >= 1.0f);  // City.java:1271
    v246 = 1.0f - (0.92f * built);  // City.java:1282
    v249 = 1.0f + ((-0.7f) * built);  // City.java:47
    v250 = night * day;  // City.java:1319
    ey = -ly;  // City.java:526
    v251 = lz >= 0.0f;  // City.java:534
    v253 = (tc_isnan(lx) || tc_isnan(1.0e-6f)) || (lx <= 1.0e-6f);  // City.java:494
    v255 = (tc_isnan(lx) || tc_isnan((-1.0e-6f))) || (lx >= (-1.0e-6f));  // City.java:494
    v256 = (tc_isnan(ey) || tc_isnan(1.0e-6f)) || (ey <= 1.0e-6f);  // City.java:495
    v257 = (tc_isnan(ey) || tc_isnan((-1.0e-6f))) || (ey >= (-1.0e-6f));  // City.java:495
    v261 = 9000.0f + (3000.0f * day);  // City.java:47
    v268 = v261 + (((2600.0f + (6400.0f * day)) - v261) * built);  // City.java:47
    v270 = 1.0f + ((-0.7f) * night);  // City.java:47
    v273 = 1.0f + ((-0.25f) * night);  // City.java:47
    v276 = 1.0f + ((-0.100000024f) * night);  // City.java:47
    v279 = 1.0f + (0.35000002f * night);  // City.java:47
    bounce = 0i;
    share = 1.0f;
    ox_1 = ox;
    oy_1 = oy;
    dx_2 = dx_1;
    dy_2 = dy_1;
    oz_1 = oz;
    dz_2 = dz_1;
    way = 0.0f;
    allR = 0.0f;
    allG = 0.0f;
    allB = 0.0f;
    matteR = 0.0f;
    matteG = 0.0f;
    matteB = 0.0f;
    first = 0.0f;
    faces = 0.0f;
    loop {
      if (bounce >= 2i) {
        break;
      } else {
        if ((tc_isnan(share) || tc_isnan(0.015f)) || (share <= 0.015f)) {
          break;
        } else {
          abs_ = abs(dx_2);  // City.java:501
          v295 = (tc_isnan(abs_) || tc_isnan(1.0e-6f)) || (abs_ <= 1.0e-6f);  // City.java:501
          if (v295) {
            ax = 1.0e-6f;
          } else {
            ax = dx_2;
          }
          abs_1 = abs(dy_2);  // City.java:502
          v3569 = (tc_isnan(abs_1) || tc_isnan(1.0e-6f)) || (abs_1 <= 1.0e-6f);  // City.java:502
          if (v3569) {
            ay = 1.0e-6f;
          } else {
            ay = dy_2;
          }
          x1 = ((-1498.5f) - ox_1) / ax;  // City.java:503
          x2 = (1498.5f - ox_1) / ax;  // City.java:504
          y1 = ((-1498.5f) - oy_1) / ay;  // City.java:505
          y2 = (1498.5f - oy_1) / ay;  // City.java:506
          in = tc_fmax(tc_fmin(x1, x2), tc_fmin(y1, y2));  // City.java:507
          out = tc_fmin(tc_fmax(x1, x2), tc_fmax(y1, y2));  // City.java:508
          max_2 = tc_fmax(0.0f, in);  // City.java:509
          if ((tc_isnan(out) || tc_isnan(max_2)) || (out > max_2)) {
            v3582 = max_2;
          } else {
            v3582 = 1.0e9f;
          }
          v3584 = ox_1 + 1500.0f;  // City.java:471
          v3585 = 1500.0f - oy_1;  // City.java:475
          ey_1 = -dy_2;  // City.java:526
          v3586 = dz_2 >= 0.0f;  // City.java:534
          v3587 = (tc_isnan(dx_2) || tc_isnan(1.0e-6f)) || (dx_2 <= 1.0e-6f);  // City.java:494
          v3588 = (tc_isnan(dx_2) || tc_isnan((-1.0e-6f))) || (dx_2 >= (-1.0e-6f));  // City.java:494
          v3589 = (tc_isnan(ey_1) || tc_isnan(1.0e-6f)) || (ey_1 <= 1.0e-6f);  // City.java:495
          v3590 = (tc_isnan(ey_1) || tc_isnan((-1.0e-6f))) || (ey_1 >= (-1.0e-6f));  // City.java:495
          k = 0i;
          outside = 1.0e9f;
          k0 = -1i;
          loop {
            if (k >= 3i) {
              break;
            } else {
              if (v152) {
                a = 1.0e9f;
              } else {
                v297 = k != 0i;  // City.java:462
                if (v297) {
                  if (k != 1i) {
                    v3595 = 690.0f;
                  } else {
                    v3595 = 2900.0f;
                  }
                } else {
                  v3595 = -3147.0f;
                }
                v3596 = ox_1 - v3595;  // City.java:963
                if (v297) {
                  if (k != 1i) {
                    v6603 = -1650.0f;
                  } else {
                    v6603 = 320.0f;
                  }
                } else {
                  v6603 = -1915.0f;
                }
                v6604 = oy_1 - v6603;  // City.java:963
                if (v295) {
                  ax_1 = 1.0e-6f;
                } else {
                  ax_1 = dx_2;
                }
                if (v3569) {
                  ay_1 = 1.0e-6f;
                } else {
                  ay_1 = dy_2;
                }
                x1_1 = ((-316.5f) - v3596) / ax_1;  // City.java:503
                x2_1 = (316.5f - v3596) / ax_1;  // City.java:504
                y1_1 = ((-316.5f) - v6604) / ay_1;  // City.java:505
                y2_1 = (316.5f - v6604) / ay_1;  // City.java:506
                in_1 = tc_fmax(tc_fmin(x1_1, x2_1), tc_fmin(y1_1, y2_1));  // City.java:507
                out_1 = tc_fmin(tc_fmax(x1_1, x2_1), tc_fmax(y1_1, y2_1));  // City.java:508
                max_3 = tc_fmax(0.0f, in_1);  // City.java:509
                if ((tc_isnan(out_1) || tc_isnan(max_3)) || (out_1 > max_3)) {
                  v7980 = max_3;
                } else {
                  v7980 = 1.0e9f;
                }
                a = v7980;
              }
              if ((tc_isnan(a) || tc_isnan(outside)) || (a >= outside)) {
                outside_1 = outside;
                k0_1 = k0;
              } else {
                v299 = a + 0.02f;  // City.java:965
                v300 = k < 0i;  // City.java:514
                if (v300) {
                  if (v154) {
                    world = 1i;
                  } else {
                    world = 0i;
                  }
                } else {
                  world = 2i;
                }
                cells = world * 9000000i;  // City.java:515
                smalls = 27000000i + ((world * 375i) * 375i);  // City.java:516
                bigs = 27421875i + ((world * 47i) * 47i);  // City.java:517
                if (v300) {
                  here = 0i;
                } else {
                  here = 9000000i;
                }
                if (v300) {
                  reach_1 = view[u32((t0 + 6i))];
                } else {
                  reach_1 = view[u32((t0 + 8i))];
                }
                if (v300) {
                  most = view[101u];
                } else {
                  most = 330.0f;
                }
                v3610 = k >= 0i;  // City.java:471
                if (v3610) {
                  if (k != 0i) {
                    if (k != 1i) {
                      v7987 = 690.0f;
                    } else {
                      v7987 = 2900.0f;
                    }
                  } else {
                    v7987 = -3147.0f;
                  }
                  v6607 = (((ox_1 - v7987) + 320.0f) + 100.0f) + f32(k * 700i);
                } else {
                  v6607 = v3584;
                }
                if (v3610) {
                  if (k != 0i) {
                    if (k != 1i) {
                      v8496 = -1650.0f;
                    } else {
                      v8496 = 320.0f;
                    }
                  } else {
                    v8496 = -1915.0f;
                  }
                  v7982 = ((v8496 + 320.0f) + 100.0f) - oy_1;
                } else {
                  v7982 = v3585;
                }
                if (v3610) {
                  left = 103.0f + f32(k * 700i);
                } else {
                  left = 1.0f;
                }
                if (v3610) {
                  up = 103.0f;
                } else {
                  up = 1.0f;
                }
                if (v3610) {
                  wide_1 = 634.0f;
                } else {
                  wide_1 = 2998.0f;
                }
                v3619 = left + wide_1;  // City.java:534
                v3620 = up + wide_1;  // City.java:534
                v3621 = (tc_isnan(reach_1) || tc_isnan(0.0f)) || (reach_1 <= 0.0f);  // City.java:560
                i = 0i;
                state = 0i;
                t = v299;
                found = 0.0f;
                loop {
                  if (i >= 3000i) {
                    break;
                  } else {
                    if (state != 0i) {
                      break;
                    } else {
                      switch (0i) {
                      default: {
                        switch (0i) {
                        default: {
                          x = v6607 + (t * dx_2);  // City.java:531
                          y = v7982 + (t * ey_1);  // City.java:532
                          z = oz_1 + (t * dz_2);  // City.java:533
                          if (!(x < left)) {
                            if (!(y < up)) {
                              if (!(x > v3619)) {
                                if (!(y > v3620)) {
                                  if (!((tc_isnan(z) || tc_isnan(most)) || (z <= most))) {
                                    if (v3586) {
                                      break;
                                    }
                                  }
                                  if ((tc_isnan(t) || tc_isnan(outside)) || (t <= outside)) {
                                    bx = floor(x * 0.015625f) * 64.0f;  // City.java:492
                                    by = floor(y * 0.015625f) * 64.0f;  // City.java:493
                                    if (v3587) {
                                      if (v3588) {
                                        tx = 1.0e9f;
                                      } else {
                                        tx = (bx - x) / dx_2;
                                      }
                                    } else {
                                      tx = ((bx + 64.0f) - x) / dx_2;
                                    }
                                    if (v3589) {
                                      if (v3590) {
                                        ty = 1.0e9f;
                                      } else {
                                        ty = (by - y) / ey_1;
                                      }
                                    } else {
                                      ty = ((by + 64.0f) - y) / ey_1;
                                    }
                                    v6620 = tc_fmax(0.0f, tc_fmin(tx, ty)) + 0.02f;  // City.java:496
                                    low = tc_fmin(z, z + (v6620 * dz_2));  // City.java:538
                                    v6623 = tc_f2i(y);  // City.java:539
                                    v6624 = v6623 / 64i;  // City.java:539
                                    v6627 = tc_f2i(x);  // City.java:539
                                    v6628 = v6627 / 64i;  // City.java:539
                                    if ((tc_isnan(low) || tc_isnan(high[u32(((bigs + (v6624 * 47i)) + v6628))])) || (low > high[u32(((bigs + (v6624 * 47i)) + v6628))])) {
                                      out_2 = v6620;
                                      state_1 = state;
                                      found_5 = found;
                                    } else {
                                      bx_1 = floor(x * 0.125f) * 8.0f;  // City.java:492
                                      by_1 = floor(y * 0.125f) * 8.0f;  // City.java:493
                                      if (v3587) {
                                        if (v3588) {
                                          tx_1 = 1.0e9f;
                                        } else {
                                          tx_1 = (bx_1 - x) / dx_2;
                                        }
                                      } else {
                                        tx_1 = ((bx_1 + 8.0f) - x) / dx_2;
                                      }
                                      if (v3589) {
                                        if (v3590) {
                                          ty_1 = 1.0e9f;
                                        } else {
                                          ty_1 = (by_1 - y) / ey_1;
                                        }
                                      } else {
                                        ty_1 = ((by_1 + 8.0f) - y) / ey_1;
                                      }
                                      v6645 = tc_fmax(0.0f, tc_fmin(tx_1, ty_1)) + 0.02f;  // City.java:496
                                      low_1 = tc_fmin(z, z + (v6645 * dz_2));  // City.java:541
                                      v6648 = v6623 / 8i;  // City.java:542
                                      v6651 = v6627 / 8i;  // City.java:542
                                      if ((tc_isnan(low_1) || tc_isnan(high[u32(((smalls + (v6648 * 375i)) + v6651))])) || (low_1 > high[u32(((smalls + (v6648 * 375i)) + v6651))])) {
                                        out_2 = v6645;
                                        state_1 = state;
                                        found_5 = found;
                                      } else {
                                        floor_ = floor(x);  // City.java:492
                                        floor_1 = floor(y);  // City.java:493
                                        if (v3587) {
                                          if (v3588) {
                                            tx_2 = 1.0e9f;
                                          } else {
                                            tx_2 = (floor_ - x) / dx_2;
                                          }
                                        } else {
                                          tx_2 = ((floor_ + 1.0f) - x) / dx_2;
                                        }
                                        if (v3589) {
                                          if (v3590) {
                                            ty_2 = 1.0e9f;
                                          } else {
                                            ty_2 = (floor_1 - y) / ey_1;
                                          }
                                        } else {
                                          ty_2 = ((floor_1 + 1.0f) - y) / ey_1;
                                        }
                                        v6668 = tc_fmax(0.0f, tc_fmin(tx_2, ty_2)) + 0.02f;  // City.java:496
                                        v6670 = z + (v6668 * dz_2);  // City.java:544
                                        low_2 = tc_fmin(z, v6670);  // City.java:544
                                        cell = (v6623 * 3000i) + v6627;  // City.java:545
                                        if ((tc_isnan(low_2) || tc_isnan((high[u32((cells + cell))] + 0.3f))) || (low_2 > (high[u32((cells + cell))] + 0.3f))) {
                                          out_2 = v6668;
                                          state_1 = state;
                                          found_5 = found;
                                        } else {
                                          switch (0i) {
                                          default: {
                                            gx = tc_fmax(0.0f, tc_fmin(2998.99f, x - 0.5f));  // City.java:174
                                            gy = tc_fmax(0.0f, tc_fmin(2998.99f, y - 0.5f));  // City.java:175
                                            ix = tc_f2i(gx);  // City.java:176
                                            iy = tc_f2i(gy);  // City.java:177
                                            fx = gx - f32(ix);  // City.java:178
                                            fy = gy - f32(iy);  // City.java:179
                                            at = (here + (iy * 3000i)) + ix;  // City.java:180
                                            v3659 = 1.0f - fx;  // City.java:181
                                            a_1 = z - ((((ground[u32(at)] * v3659) + (ground[u32((at + 1i))] * fx)) * (1.0f - fy)) + (((ground[u32((at + 3000i))] * v3659) + (ground[u32(((at + 3000i) + 1i))] * fx)) * fy));  // City.java:548
                                            gx_1 = tc_fmax(0.0f, tc_fmin(2998.99f, (x + (v6668 * dx_2)) - 0.5f));  // City.java:174
                                            gy_1 = tc_fmax(0.0f, tc_fmin(2998.99f, (y + (v6668 * ey_1)) - 0.5f));  // City.java:175
                                            ix_1 = tc_f2i(gx_1);  // City.java:176
                                            iy_1 = tc_f2i(gy_1);  // City.java:177
                                            fx_1 = gx_1 - f32(ix_1);  // City.java:178
                                            fy_1 = gy_1 - f32(iy_1);  // City.java:179
                                            at_1 = (here + (iy_1 * 3000i)) + ix_1;  // City.java:180
                                            v3693 = 1.0f - fx_1;  // City.java:181
                                            b = v6670 - ((((ground[u32(at_1)] * v3693) + (ground[u32((at_1 + 1i))] * fx_1)) * (1.0f - fy_1)) + (((ground[u32((at_1 + 3000i))] * v3693) + (ground[u32(((at_1 + 3000i) + 1i))] * fx_1)) * fy_1));  // City.java:549
                                            if (!(a_1 <= 0.0f)) {
                                              if ((tc_isnan(b) || tc_isnan(0.0f)) || (b > 0.0f)) {
                                                best_1 = 1.0e9f;
                                                break;
                                              }
                                            }
                                            if ((tc_isnan(a_1) || tc_isnan(0.0f)) || (a_1 > 0.0f)) {
                                              best = t + ((v6668 * a_1) / (a_1 - b));
                                            } else {
                                              best = t;
                                            }
                                            light[u32((3i * id))] = (-1.0f);  // City.java:552
                                            best_1 = best;
                                          }
                                          }
                                          if (v3610) {
                                            layer = 8i;
                                          } else {
                                            layer = 0i;
                                          }
                                          v3721 = t + v6668;  // City.java:556
                                          layer_1 = layer;
                                          best_2 = best_1;
                                          loop {
                                            if (v3610) {
                                              v3722 = 9i;
                                            } else {
                                              v3722 = 8i;
                                            }
                                            if (layer_1 >= v3722) {
                                              thing = things[u32((here + cell))];  // City.java:559
                                              if (v3621) {
                                                best_6 = best_2;
                                              } else {
                                                if ((thing & 1023i) <= 0i) {
                                                  best_6 = best_2;
                                                } else {
                                                  if (((thing >> 26u) & 1i) != 0i) {
                                                    best_6 = best_2;
                                                  } else {
                                                    j = 0i;
                                                    best_4 = best_2;
                                                    loop {
                                                      if (j >= 4i) {
                                                        best_6 = best_4;
                                                        break;
                                                      } else {
                                                        s_2 = t + (((f32(j) + 0.5f) * 0.25f) * v6668);  // City.java:562
                                                        if ((tc_isnan(s_2) || tc_isnan(best_4)) || (s_2 >= best_4)) {
                                                          best_5 = best_4;
                                                        } else {
                                                          if (v300) {
                                                            v3747 = 0i;
                                                          } else {
                                                            v3747 = 1i;
                                                          }
                                                          v3749 = v6607 + (s_2 * dx_2);  // City.java:563
                                                          v3751 = v7982 + (s_2 * ey_1);  // City.java:563
                                                          v3755 = (oz_1 + (s_2 * dz_2)) - ground[u32((here + cell))];  // City.java:563
                                                          v3756 = v3747 == 0i;  // City.java:435
                                                          if (v3756) {
                                                            from_ = 0i;
                                                          } else {
                                                            from_ = 9000000i;
                                                          }
                                                          thing_1 = things[u32(((from_ + (max(0i, min(2999i, tc_f2i(v3751))) * 3000i)) + max(0i, min(2999i, tc_f2i(v3749)))))];  // City.java:436
                                                          gx_2 = tc_fmax(0.0f, tc_fmin(2998.99f, v3749 - 0.5f));  // City.java:186
                                                          gy_2 = tc_fmax(0.0f, tc_fmin(2998.99f, v3751 - 0.5f));  // City.java:187
                                                          ix_2 = tc_f2i(gx_2);  // City.java:188
                                                          iy_2 = tc_f2i(gy_2);  // City.java:189
                                                          fx_2 = gx_2 - f32(ix_2);  // City.java:190
                                                          fy_2 = gy_2 - f32(iy_2);  // City.java:191
                                                          at_4 = (from_ + (iy_2 * 3000i)) + ix_2;  // City.java:192
                                                          v6831 = 1.0f - fx_2;  // City.java:193
                                                          a_6 = (f32(things[u32(at_4)] & 1023i) * v6831) + (f32(things[u32((at_4 + 1i))] & 1023i) * fx_2);  // City.java:193
                                                          b_4 = (f32(things[u32((at_4 + 3000i))] & 1023i) * v6831) + (f32(things[u32(((at_4 + 3000i) + 1i))] & 1023i) * fx_2);  // City.java:194
                                                          v6855 = 0.25f * ((a_6 * (1.0f - fy_2)) + (b_4 * fy_2));  // City.java:195
                                                          if (v3756) {
                                                            max_8 = tc_fmax(0.0f, tc_fmin(1.0f, (reach_1 - (f32((thing_1 >> 10u) & 255i) * 10.5f)) / 90.0f));  // City.java:43
                                                            v6873 = (max_8 * max_8) * (3.0f - (2.0f * max_8));
                                                          } else {
                                                            v6873 = 1.0f;
                                                          }
                                                          high_1 = v6855 * v6873;  // City.java:437
                                                          if (v3756) {
                                                            gx_3 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * v3749) - 0.5f));  // City.java:200
                                                            gy_3 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * v3751) - 0.5f));  // City.java:201
                                                            ix_3 = tc_f2i(gx_3);  // City.java:202
                                                            iy_3 = tc_f2i(gy_3);  // City.java:203
                                                            fx_3 = gx_3 - f32(ix_3);  // City.java:204
                                                            fy_3 = gy_3 - f32(iy_3);  // City.java:205
                                                            at_5 = (108000000i + (iy_3 * 6000i)) + ix_3;  // City.java:206
                                                            v6896 = 1.0f - fx_3;  // City.java:207
                                                            a_7 = (f32((photo[u32(at_5)] >> 16u) & 255i) * v6896) + (f32((photo[u32((at_5 + 1i))] >> 16u) & 255i) * fx_3);  // City.java:207
                                                            b_5 = (f32((photo[u32((at_5 + 6000i))] >> 16u) & 255i) * v6896) + (f32((photo[u32(((at_5 + 6000i) + 1i))] >> 16u) & 255i) * fx_3);  // City.java:208
                                                            d = (((a_7 * (1.0f - fy_3)) + (b_5 * fy_3)) - 128.0f) * 0.0625f;
                                                          } else {
                                                            d = -8.0f;
                                                          }
                                                          switch (0i) {
                                                          default: {
                                                            round_ = high_1 * (0.55f + (0.45f * tc_fmax(0.0f, tc_fmin(1.0f, (-d) * 0.7f))));  // City.java:439
                                                            if (!((tc_isnan(d) || tc_isnan(0.0f)) || (d >= 0.0f))) {
                                                              if (!(((thing_1 >> 26u) & 1i) != 0i)) {
                                                                if (!((tc_isnan(v3755) || tc_isnan(round_)) || (v3755 >= round_))) {
                                                                  if (!((tc_isnan(v3755) || tc_isnan((0.28f * high_1))) || (v3755 <= (0.28f * high_1)))) {
                                                                    is_4 = 1i;
                                                                    break;
                                                                  }
                                                                }
                                                              }
                                                            }
                                                            is_4 = 0i;
                                                          }
                                                          }
                                                          if (is_4 == 0i) {
                                                            is_6 = is_4;
                                                          } else {
                                                            switch (0i) {
                                                            default: {
                                                              h_3 = (((tc_f2i(v3749 * 1.3f) * 31i) + tc_f2i((v3755 * 1.3f) + 40.0f)) * 374761393i) + (tc_f2i(v3751 * 1.3f) * 668265263i);  // City.java:56
                                                              h_4 = (h_3 ^ bitcast<i32>(bitcast<u32>(h_3) >> 13u)) * 1274126177i;  // City.java:57
                                                              if (!((tc_isnan((f32((h_4 ^ bitcast<i32>(bitcast<u32>(h_4) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.25f)) || ((f32((h_4 ^ bitcast<i32>(bitcast<u32>(h_4) >> 16u)) & 65535i) * 1.5258789e-5f) <= 0.25f))) {
                                                                h_5 = (((tc_f2i(v3749 * 5.5f) * 31i) + tc_f2i((v3755 * 5.5f) + 40.0f)) * 374761393i) + (tc_f2i(v3751 * 5.5f) * 668265263i);  // City.java:56
                                                                h_6 = (h_5 ^ bitcast<i32>(bitcast<u32>(h_5) >> 13u)) * 1274126177i;  // City.java:57
                                                                if (!((tc_isnan((f32((h_6 ^ bitcast<i32>(bitcast<u32>(h_6) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_6 ^ bitcast<i32>(bitcast<u32>(h_6) >> 16u)) & 65535i) * 1.5258789e-5f) <= 0.45f))) {
                                                                  is_5 = 1i;
                                                                  break;
                                                                }
                                                              }
                                                              is_5 = 0i;
                                                            }
                                                            }
                                                            is_6 = is_5;
                                                          }
                                                          if (is_6 == 0i) {
                                                            best_5 = best_4;
                                                          } else {
                                                            light[u32((3i * id))] = (-2.0f);  // City.java:565
                                                            best_5 = s_2;
                                                          }
                                                        }
                                                        j = j + 1i;  // City.java:561
                                                        best_4 = best_5;
                                                      }
                                                    }
                                                  }
                                                }
                                              }
                                              if ((tc_isnan(best_6) || tc_isnan(1.0e9f)) || (best_6 >= 1.0e9f)) {
                                                out_2 = v6668;
                                                state_1 = state;
                                                found_5 = found;
                                                break;
                                              } else {
                                                out_2 = v6668;
                                                state_1 = 1i;
                                                found_5 = best_6;
                                                break;
                                              }
                                            } else {
                                              switch (0i) {
                                              default: {
                                                if (!(layer_1 == 8i)) {
                                                  switch (0i) {
                                                  default: {
                                                    switch (0i) {
                                                    default: {
                                                      if (!(layer_1 == 0i)) {
                                                        if (layer_1 != 1i) {
                                                          if (layer_1 != 2i) {
                                                            if (!((tc_isnan(view[u32(((t0 + layer_1) - 3i))]) || tc_isnan(0.0f)) || (view[u32(((t0 + layer_1) - 3i))] <= 0.0f))) {
                                                              break;
                                                            }
                                                          } else {
                                                            if (!((tc_isnan(view[u32((t0 + 7i))]) || tc_isnan(0.0f)) || (view[u32((t0 + 7i))] <= 0.0f))) {
                                                              break;
                                                            }
                                                          }
                                                        } else {
                                                          if (!((tc_isnan(view[u32((t0 + 6i))]) || tc_isnan(0.0f)) || (view[u32((t0 + 6i))] <= 0.0f))) {
                                                            break;
                                                          }
                                                        }
                                                        v6689 = 0i;
                                                        jump = 1i; break;
                                                      }
                                                    }
                                                    }
                                                    if (jump == 1i) {
                                                      jump = 0i;
                                                      break;
                                                    }
                                                    v6689 = 1i;
                                                  }
                                                  }
                                                  if (v6689 == 0i) {
                                                    best_3 = best_2;
                                                    break;
                                                  }
                                                }
                                                what = shapes[u32(((4i + (layer_1 * 9000000i)) + cell))];  // City.java:331
                                                if (what == 0i) {
                                                  found_4 = 1.0e9f;
                                                } else {
                                                  v6691 = what <= 0i;  // City.java:333
                                                  if (v6691) {
                                                    what_1 = shapes[u32(((4i + (layer_1 * 9000000i)) + cell))];  // City.java:237
                                                    if (what_1 >= 0i) {
                                                      is_2 = what_1;
                                                    } else {
                                                      at_2 = (shapes[0u] - what_1) - 1i;  // City.java:240
                                                      is = shapes[u32(at_2)];  // City.java:241
                                                      many = shapes[u32((at_2 + 1i))];  // City.java:242
                                                      v8002 = cell % 3000i;  // City.java:243
                                                      mx = f32(v8002) + 0.513f;  // City.java:243
                                                      v8005 = cell / 3000i;  // City.java:244
                                                      my = f32(v8005) + 0.507f;  // City.java:244
                                                      dx_3 = x - mx;  // City.java:245
                                                      dy_3 = y - my;  // City.java:246
                                                      v8008 = at_2 + 2i;  // City.java:249
                                                      i_1 = 0i;
                                                      last = 0.0f;
                                                      loop {
                                                        if (i_1 >= many) {
                                                          is_2 = is;
                                                          break;
                                                        } else {
                                                          wall = shapes[u32((v8008 + i_1))];  // City.java:249
                                                          w = shapes[2u] + (wall * 7i);  // City.java:250
                                                          ax_2 = forms[u32(w)];  // City.java:251
                                                          ay_2 = forms[u32((w + 1i))];  // City.java:252
                                                          bx_2 = forms[u32((w + 2i))] - ax_2;  // City.java:253
                                                          by_2 = forms[u32((w + 3i))] - ay_2;  // City.java:254
                                                          turn_1 = (bx_2 * dy_3) - (by_2 * dx_3);  // City.java:255
                                                          if (turn_1 == 0.0f) {
                                                            last_1 = last;
                                                            is_1 = is;
                                                          } else {
                                                            v8026 = mx - ax_2;  // City.java:257
                                                            v8028 = my - ay_2;  // City.java:257
                                                            s = ((by_2 * v8026) - (bx_2 * v8028)) / turn_1;  // City.java:257
                                                            along = ((dy_3 * v8026) - (dx_3 * v8028)) / turn_1;  // City.java:258
                                                            if ((tc_isnan(s) || tc_isnan(last)) || (s <= last)) {
                                                              last_1 = last;
                                                              is_1 = is;
                                                            } else {
                                                              if ((tc_isnan(s) || tc_isnan(1.0f)) || (s > 1.0f)) {
                                                                last_1 = last;
                                                                is_1 = is;
                                                              } else {
                                                                if ((tc_isnan(along) || tc_isnan(0.0f)) || (along < 0.0f)) {
                                                                  last_1 = last;
                                                                  is_1 = is;
                                                                } else {
                                                                  if ((tc_isnan(along) || tc_isnan(1.0f)) || (along > 1.0f)) {
                                                                    last_1 = last;
                                                                    is_1 = is;
                                                                  } else {
                                                                    v8040 = shapes[1u] + (2i * wall);  // City.java:261
                                                                    if ((tc_isnan(turn_1) || tc_isnan(0.0f)) || (turn_1 <= 0.0f)) {
                                                                      v8042 = 1i;
                                                                    } else {
                                                                      v8042 = 0i;
                                                                    }
                                                                    is_1 = shapes[u32((v8040 + v8042))];  // City.java:261
                                                                    last_1 = s;
                                                                  }
                                                                }
                                                              }
                                                            }
                                                          }
                                                          i_1 = i_1 + 1i;  // City.java:248
                                                          last = last_1;
                                                          is = is_1;
                                                        }
                                                      }
                                                    }
                                                    now = is_2;
                                                  } else {
                                                    now = what;
                                                  }
                                                  if (v6691) {
                                                    at_3 = (shapes[0u] - what) - 1i;
                                                  } else {
                                                    at_3 = 0i;
                                                  }
                                                  if (v6691) {
                                                    many_1 = shapes[u32((at_3 + 1i))];
                                                  } else {
                                                    many_1 = 0i;
                                                  }
                                                  v6699 = at_3 + 2i;  // City.java:345
                                                  v6700 = layer_1 != 0i;  // City.java:97
                                                  v6701 = layer_1 != 1i;  // City.java:101
                                                  v6702 = layer_1 != 2i;  // City.java:103
                                                  v6703 = layer_1 != 8i;  // City.java:105
                                                  v6704 = layer_1 <= 2i;  // City.java:107
                                                  step_ = 0i;
                                                  go = 1i;
                                                  a_2 = t;
                                                  wall_1 = -1i;
                                                  now_1 = now;
                                                  before = 0i;
                                                  found_1 = 1.0e9f;
                                                  loop {
                                                    if (step_ >= 14i) {
                                                      found_4 = found_1;
                                                      break;
                                                    } else {
                                                      if (go == 0i) {
                                                        found_4 = found_1;
                                                        break;
                                                      } else {
                                                        i_2 = 0i;
                                                        next = v3721;
                                                        through = -1i;
                                                        left_1 = 0i;
                                                        loop {
                                                          if (i_2 >= many_1) {
                                                            break;
                                                          } else {
                                                            switch (0i) {
                                                            default: {
                                                              one_1 = shapes[u32((v6699 + i_2))];  // City.java:345
                                                              w_1 = shapes[2u] + (one_1 * 7i);  // City.java:346
                                                              ax_3 = v6607 - forms[u32(w_1)];  // City.java:347
                                                              ay_3 = v7982 - forms[u32((w_1 + 1i))];  // City.java:348
                                                              bx_3 = forms[u32((w_1 + 2i))] - forms[u32(w_1)];  // City.java:349
                                                              by_3 = forms[u32((w_1 + 3i))] - forms[u32((w_1 + 1i))];  // City.java:350
                                                              turn_2 = (bx_3 * ey_1) - (by_3 * dx_2);  // City.java:351
                                                              if (turn_2 == 0.0f) {
                                                                next_1 = next;
                                                                through_1 = through;
                                                                left_3 = left_1;
                                                              } else {
                                                                s_1 = ((by_3 * ax_3) - (bx_3 * ay_3)) / turn_2;  // City.java:353
                                                                if (!(s_1 > a_2)) {
                                                                  if ((tc_isnan(s_1) || tc_isnan(a_2)) || (s_1 != a_2)) {
                                                                    next_1 = next;
                                                                    through_1 = through;
                                                                    left_3 = left_1;
                                                                    break;
                                                                  } else {
                                                                    if (one_1 <= wall_1) {
                                                                      next_1 = next;
                                                                      through_1 = through;
                                                                      left_3 = left_1;
                                                                      break;
                                                                    }
                                                                  }
                                                                }
                                                                if ((tc_isnan(s_1) || tc_isnan(next)) || (s_1 >= next)) {
                                                                  next_1 = next;
                                                                  through_1 = through;
                                                                  left_3 = left_1;
                                                                } else {
                                                                  if ((tc_isnan(abs(bx_3)) || tc_isnan(abs(by_3))) || (abs(bx_3) <= abs(by_3))) {
                                                                    along_1 = (ay_3 + (s_1 * ey_1)) / by_3;
                                                                  } else {
                                                                    along_1 = (ax_3 + (s_1 * dx_2)) / bx_3;
                                                                  }
                                                                  if ((tc_isnan(along_1) || tc_isnan((-1.0e-4f))) || (along_1 < (-1.0e-4f))) {
                                                                    next_1 = next;
                                                                    through_1 = through;
                                                                    left_3 = left_1;
                                                                  } else {
                                                                    if ((tc_isnan(along_1) || tc_isnan(1.0001f)) || (along_1 > 1.0001f)) {
                                                                      next_1 = next;
                                                                      through_1 = through;
                                                                      left_3 = left_1;
                                                                    } else {
                                                                      if ((tc_isnan(turn_2) || tc_isnan(0.0f)) || (turn_2 <= 0.0f)) {
                                                                        left_2 = 0i;
                                                                      } else {
                                                                        left_2 = 1i;
                                                                      }
                                                                      next_1 = s_1;
                                                                      through_1 = one_1;
                                                                      left_3 = left_2;
                                                                    }
                                                                  }
                                                                }
                                                              }
                                                            }
                                                            }
                                                            i_2 = i_2 + 1i;  // City.java:344
                                                            next = next_1;
                                                            through = through_1;
                                                            left_1 = left_3;
                                                          }
                                                        }
                                                        if (now_1 <= 0i) {
                                                          go_2 = go;
                                                          found_3 = found_1;
                                                        } else {
                                                          switch (0i) {
                                                          default: {
                                                            r = now_1 * 17i;  // City.java:91
                                                            max_4 = tc_fmax(0.0f, tc_fmin(1.0f, (view[u32((t0 + 6i))] - (forms[u32((r + 13i))] * 10.5f)) / 90.0f));  // City.java:43
                                                            v6770 = (max_4 * max_4) * (3.0f - (2.0f * max_4));  // City.java:52
                                                            year = view[u32((t0 + 5i))];  // City.java:93
                                                            step_1 = forms[u32((r + 14i))];  // City.java:94
                                                            came = forms[u32((r + 15i))];  // City.java:95
                                                            if (!v6700) {
                                                              if (!((tc_isnan(step_1) || tc_isnan(0.0f)) || (step_1 <= 0.0f))) {
                                                                v8048 = step_1 - tc_fmin(4.0f, step_1);  // City.java:98
                                                                max_5 = tc_fmax(0.0f, tc_fmin(1.0f, (year - v8048) / (step_1 - v8048)));  // City.java:43
                                                                is_3 = (max_5 * max_5) * (3.0f - (2.0f * max_5));
                                                                break;
                                                              }
                                                            }
                                                            if (!v6700) {
                                                              if (!((tc_isnan(came) || tc_isnan(0.0f)) || (came <= 0.0f))) {
                                                                v8059 = came - 1.0f;  // City.java:100
                                                                max_6 = tc_fmax(0.0f, tc_fmin(1.0f, (year - v8059) / (came - v8059)));  // City.java:43
                                                                is_3 = v6770 * ((max_6 * max_6) * (3.0f - (2.0f * max_6)));  // City.java:100
                                                                break;
                                                              }
                                                            }
                                                            if (v6701) {
                                                              if (v6702) {
                                                                if (v6703) {
                                                                  if (v6704) {
                                                                    is_3 = v6770;
                                                                  } else {
                                                                    is_3 = view[u32(((t0 + layer_1) - 3i))] * (1.0f - v6770);  // City.java:108
                                                                  }
                                                                } else {
                                                                  is_3 = view[u32((t0 + 8i))];  // City.java:106
                                                                }
                                                              } else {
                                                                is_3 = view[u32((t0 + 7i))];  // City.java:104
                                                              }
                                                            } else {
                                                              v8069 = came - 1.0f;  // City.java:102
                                                              max_7 = tc_fmax(0.0f, tc_fmin(1.0f, (year - v8069) / (came - v8069)));  // City.java:43
                                                              is_3 = v6770 * (1.0f - ((max_7 * max_7) * (3.0f - (2.0f * max_7))));  // City.java:102
                                                            }
                                                          }
                                                          }
                                                          if ((tc_isnan(is_3) || tc_isnan(0.002f)) || (is_3 <= 0.002f)) {
                                                            go_2 = go;
                                                            found_3 = found_1;
                                                          } else {
                                                            x_1 = v6607 - forms[u32((r + 3i))];  // City.java:308
                                                            y_1 = v7982 - forms[u32((r + 4i))];  // City.java:309
                                                            z_1 = oz_1 - forms[u32((r + 12i))];  // City.java:310
                                                            steep = forms[u32((r + 5i))];  // City.java:290
                                                            if ((tc_isnan(steep) || tc_isnan(0.0f)) || (steep != 0.0f)) {
                                                              if ((tc_isnan(steep) || tc_isnan(0.0f)) || (steep <= 0.0f)) {
                                                                v8503 = 3i;
                                                              } else {
                                                                v8503 = 4i;
                                                              }
                                                            } else {
                                                              v8503 = 1i;
                                                            }
                                                            k_1 = 0i;
                                                            b_1 = next;
                                                            a_3 = a_2;
                                                            loop {
                                                              if (k_1 >= v8503) {
                                                                break;
                                                              } else {
                                                                steep_1 = forms[u32((r + 5i))];  // City.java:271
                                                                forms_val = forms[u32(r)];  // City.java:272
                                                                if ((tc_isnan(steep_1) || tc_isnan(0.0f)) || (steep_1 != 0.0f)) {
                                                                  cos_ = forms[u32((r + 6i))];  // City.java:276
                                                                  sin_ = forms[u32((r + 7i))];  // City.java:277
                                                                  u = (x_1 * cos_) + (y_1 * sin_);  // City.java:278
                                                                  v = (y_1 * cos_) - (x_1 * sin_);  // City.java:279
                                                                  if ((tc_isnan(steep_1) || tc_isnan(0.0f)) || (steep_1 <= 0.0f)) {
                                                                    if (k_1 != 2i) {
                                                                      v8532 = -steep_1;  // City.java:283
                                                                      forms_val_1 = forms[u32((r + 1i))];  // City.java:283
                                                                      if (k_1 != 0i) {
                                                                        v8536 = -v;
                                                                      } else {
                                                                        v8536 = v;
                                                                      }
                                                                      v8539 = v8532 * (forms_val_1 + v8536);
                                                                    } else {
                                                                      v8539 = forms[u32((r + 2i))];
                                                                    }
                                                                    h = forms_val + v8539;  // City.java:283
                                                                  } else {
                                                                    if (k_1 != 0i) {
                                                                      if (k_1 != 1i) {
                                                                        if (k_1 != 2i) {
                                                                          v8528 = -v;
                                                                        } else {
                                                                          v8528 = v;
                                                                        }
                                                                      } else {
                                                                        v8528 = -u;
                                                                      }
                                                                    } else {
                                                                      v8528 = u;
                                                                    }
                                                                    h = forms_val - (steep_1 * v8528);  // City.java:281
                                                                  }
                                                                } else {
                                                                  h = forms_val + ((forms[u32((r + 1i))] * x_1) + (forms[u32((r + 2i))] * y_1));  // City.java:274
                                                                }
                                                                above = z_1 - (is_3 * h);  // City.java:315
                                                                steep_2 = forms[u32((r + 5i))];  // City.java:271
                                                                h_1 = forms[u32(r)] * 0.0f;  // City.java:272
                                                                if ((tc_isnan(steep_2) || tc_isnan(0.0f)) || (steep_2 != 0.0f)) {
                                                                  cos_1 = forms[u32((r + 6i))];  // City.java:276
                                                                  sin_1 = forms[u32((r + 7i))];  // City.java:277
                                                                  u_1 = (dx_2 * cos_1) + (ey_1 * sin_1);  // City.java:278
                                                                  v_1 = (ey_1 * cos_1) - (dx_2 * sin_1);  // City.java:279
                                                                  if ((tc_isnan(steep_2) || tc_isnan(0.0f)) || (steep_2 <= 0.0f)) {
                                                                    if (k_1 != 2i) {
                                                                      v8755 = -steep_2;  // City.java:283
                                                                      v8757 = forms[u32((r + 1i))] * 0.0f;  // City.java:283
                                                                      if (k_1 != 0i) {
                                                                        v8760 = -v_1;
                                                                      } else {
                                                                        v8760 = v_1;
                                                                      }
                                                                      v8763 = v8755 * (v8757 + v8760);
                                                                    } else {
                                                                      v8763 = forms[u32((r + 2i))] * 0.0f;
                                                                    }
                                                                    h_2 = h_1 + v8763;  // City.java:283
                                                                  } else {
                                                                    if (k_1 != 0i) {
                                                                      if (k_1 != 1i) {
                                                                        if (k_1 != 2i) {
                                                                          v8750 = -v_1;
                                                                        } else {
                                                                          v8750 = v_1;
                                                                        }
                                                                      } else {
                                                                        v8750 = -u_1;
                                                                      }
                                                                    } else {
                                                                      v8750 = u_1;
                                                                    }
                                                                    h_2 = h_1 - (steep_2 * v8750);  // City.java:281
                                                                  }
                                                                } else {
                                                                  h_2 = h_1 + ((forms[u32((r + 1i))] * dx_2) + (forms[u32((r + 2i))] * ey_1));  // City.java:274
                                                                }
                                                                rise = dz_2 - (is_3 * h_2);  // City.java:316
                                                                if ((tc_isnan(abs(rise)) || tc_isnan(1.0e-7f)) || (abs(rise) >= 1.0e-7f)) {
                                                                  if ((tc_isnan(rise) || tc_isnan(0.0f)) || (rise >= 0.0f)) {
                                                                    b_3 = tc_fmin(b_1, (-above) / rise);  // City.java:322
                                                                    a_4 = a_3;
                                                                  } else {
                                                                    a_4 = tc_fmax(a_3, (-above) / rise);  // City.java:320
                                                                    b_3 = b_1;
                                                                  }
                                                                } else {
                                                                  if ((tc_isnan(above) || tc_isnan(0.0f)) || (above <= 0.0f)) {
                                                                    b_2 = b_1;
                                                                  } else {
                                                                    b_2 = -1.0f;
                                                                  }
                                                                  b_3 = b_2;
                                                                  a_4 = a_3;
                                                                }
                                                                k_1 = k_1 + 1i;  // City.java:314
                                                                b_1 = b_3;
                                                                a_3 = a_4;
                                                              }
                                                            }
                                                            if ((tc_isnan(a_3) || tc_isnan(b_1)) || (a_3 > b_1)) {
                                                              v8095 = 1.0e9f;
                                                            } else {
                                                              v8095 = a_3;
                                                            }
                                                            if ((tc_isnan(v8095) || tc_isnan(best_2)) || (v8095 >= best_2)) {
                                                              found_2 = found_1;
                                                            } else {
                                                              light[u32((3i * id))] = f32((now_1 * 9i) + layer_1);  // City.java:370
                                                              if ((tc_isnan(v8095) || tc_isnan(a_2)) || (v8095 > a_2)) {
                                                                v6793 = -1.0f;
                                                              } else {
                                                                v6793 = f32(wall_1);
                                                              }
                                                              light[u32(((3i * id) + 1i))] = v6793;  // City.java:371
                                                              light[u32(((3i * id) + 2i))] = f32(before);  // City.java:372
                                                              found_2 = v8095;
                                                            }
                                                            if ((tc_isnan(v8095) || tc_isnan(1.0e9f)) || (v8095 != 1.0e9f)) {
                                                              go_1 = 0i;
                                                            } else {
                                                              go_1 = 1i;
                                                            }
                                                            go_2 = go_1;
                                                            found_3 = found_2;
                                                          }
                                                        }
                                                        if (through >= 0i) {
                                                          pair = shapes[1u] + (2i * through);  // City.java:380
                                                          v6799 = left_1 == 0i;  // City.java:381
                                                          if (v6799) {
                                                            v6800 = 1i;
                                                          } else {
                                                            v6800 = 0i;
                                                          }
                                                          now_2 = shapes[u32((pair + v6800))];  // City.java:381
                                                          if (v6799) {
                                                            v6803 = 0i;
                                                          } else {
                                                            v6803 = 1i;
                                                          }
                                                          switch (0i) {
                                                          default: {
                                                            before_1 = shapes[u32((pair + v6803))];  // City.java:382
                                                            if (!(go_2 == 0i)) {
                                                              if (!((tc_isnan(next) || tc_isnan(best_2)) || (next >= best_2))) {
                                                                go_3 = 1i;
                                                                break;
                                                              }
                                                            }
                                                            go_3 = 0i;
                                                          }
                                                          }
                                                          go_4 = go_3;
                                                          a_5 = next;
                                                          wall_2 = through;
                                                          now_3 = now_2;
                                                          before_2 = before_1;
                                                        } else {
                                                          go_4 = 0i;
                                                          a_5 = a_2;
                                                          wall_2 = wall_1;
                                                          now_3 = now_1;
                                                          before_2 = before;
                                                        }
                                                        step_ = step_ + 1i;  // City.java:340
                                                        go = go_4;
                                                        a_2 = a_5;
                                                        wall_1 = wall_2;
                                                        now_1 = now_3;
                                                        before = before_2;
                                                        found_1 = found_3;
                                                      }
                                                    }
                                                  }
                                                }
                                                best_3 = tc_fmin(best_2, found_4);  // City.java:556
                                              }
                                              }
                                              layer_1 = layer_1 + 1i;  // City.java:554
                                              best_2 = best_3;
                                            }
                                          }
                                        }
                                      }
                                    }
                                    t_1 = t + out_2;  // City.java:576
                                    state_2 = state_1;
                                    found_6 = found_5;
                                    jump = 2i; break;
                                  }
                                }
                              }
                            }
                          }
                        }
                        }
                        if (jump == 2i) {
                          jump = 0i;
                          break;
                        }
                        state_2 = 2i;
                        t_1 = t;
                        found_6 = found;
                      }
                      }
                      i = i + 1i;  // City.java:530
                      state = state_2;
                      t = t_1;
                      found = found_6;
                    }
                  }
                }
                if (state != 1i) {
                  v3763 = -t;
                } else {
                  v3763 = tc_fmax(found, 0.001f);
                }
                if ((tc_isnan(v3763) || tc_isnan(0.0f)) || (v3763 <= 0.0f)) {
                  outside_1 = outside;
                  k0_1 = k0;
                } else {
                  outside_1 = v3763;
                  k0_1 = k;
                }
              }
              k = k + 1i;  // City.java:962
              outside = outside_1;
              k0 = k0_1;
            }
          }
          v301 = (tc_isnan(v3582) || tc_isnan(0.0f)) || (v3582 <= 0.0f);  // City.java:972
          if (v301) {
            t_4 = -1.0f;
          } else {
            min_ = tc_fmin(v3582, outside);  // City.java:972
            x0 = (ox_1 + 5600.0f) * 0.125f;  // City.java:585
            y0 = (5600.0f - oy_1) * 0.125f;  // City.java:586
            v306 = (tc_isnan(dz_2) || tc_isnan(0.0f)) || (dz_2 < 0.0f);  // City.java:595
            i_3 = 0i;
            state_3 = 0i;
            t_2 = 1.0f;
            last_2 = 1.0f;
            loop {
              if (i_3 >= 1100i) {
                break;
              } else {
                if (state_3 != 0i) {
                  break;
                } else {
                  switch (0i) {
                  default: {
                    switch (0i) {
                    default: {
                      x_2 = x0 + ((t_2 * dx_2) * 0.125f);  // City.java:592
                      y_2 = y0 - ((t_2 * dy_2) * 0.125f);  // City.java:593
                      z_2 = oz_1 + (t_2 * dz_2);  // City.java:594
                      if (!(t_2 > min_)) {
                        if (!(x_2 < 1.0f)) {
                          if (!(y_2 < 1.0f)) {
                            if (!(x_2 > 1399.0f)) {
                              if (!(y_2 > 1399.0f)) {
                                if (!((tc_isnan(z_2) || tc_isnan(330.0f)) || (z_2 <= 330.0f))) {
                                  if (!v306) {
                                    break;
                                  }
                                }
                                switch (0i) {
                                default: {
                                  gx_4 = tc_fmax(0.0f, tc_fmin(1398.99f, x_2 - 0.5f));  // City.java:174
                                  gy_4 = tc_fmax(0.0f, tc_fmin(1398.99f, y_2 - 0.5f));  // City.java:175
                                  ix_4 = tc_f2i(gx_4);  // City.java:176
                                  iy_4 = tc_f2i(gy_4);  // City.java:177
                                  fx_4 = gx_4 - f32(ix_4);  // City.java:178
                                  fy_4 = gy_4 - f32(iy_4);  // City.java:179
                                  iy_off = iy_4 * 1400i;  // City.java:180
                                  at_6 = iy_off + ix_4;  // City.java:180
                                  v3792 = 1.0f - fx_4;  // City.java:181
                                  v3799 = 1.0f - fy_4;  // City.java:181
                                  v3811 = (((far[u32(at_6)] * v3792) + (far[u32((at_6 + 1i))] * fx_4)) * v3799) + (((far[u32((at_6 + 1400i))] * v3792) + (far[u32(((at_6 + 1400i) + 1i))] * fx_4)) * fy_4);  // City.java:181
                                  at_7 = (1960000i + iy_off) + ix_4;  // City.java:180
                                  high_2 = tc_fmax((((far[u32(at_7)] * v3792) + (far[u32((at_7 + 1i))] * fx_4)) * v3799) + (((far[u32((at_7 + 1400i))] * v3792) + (far[u32(((at_7 + 1400i) + 1i))] * fx_4)) * fy_4), v3811 + far[u32(((3920000i + (max(0i, min(1399i, tc_f2i(y_2))) * 1400i)) + max(0i, min(1399i, tc_f2i(x_2)))))]);  // City.java:486
                                  if (!v152) {
                                    mx_1 = (x_2 * 8.0f) - 5600.0f;  // City.java:450
                                    my_1 = 5600.0f - (y_2 * 8.0f);  // City.java:451
                                    k_2 = 0i;
                                    is_7 = -1i;
                                    loop {
                                      if (k_2 >= 3i) {
                                        break;
                                      } else {
                                        v8098 = k_2 != 0i;  // City.java:462
                                        if (v8098) {
                                          if (k_2 != 1i) {
                                            v8547 = 690.0f;
                                          } else {
                                            v8547 = 2900.0f;
                                          }
                                        } else {
                                          v8547 = -3147.0f;
                                        }
                                        if ((tc_isnan(abs(mx_1 - v8547)) || tc_isnan(318.0f)) || (abs(mx_1 - v8547) >= 318.0f)) {
                                          is_8 = is_7;
                                        } else {
                                          if (v8098) {
                                            if (k_2 != 1i) {
                                              v8556 = -1650.0f;
                                            } else {
                                              v8556 = 320.0f;
                                            }
                                          } else {
                                            v8556 = -1915.0f;
                                          }
                                          if ((tc_isnan(abs(my_1 - v8556)) || tc_isnan(318.0f)) || (abs(my_1 - v8556) >= 318.0f)) {
                                            is_8 = is_7;
                                          } else {
                                            is_8 = k_2;
                                          }
                                        }
                                        k_2 = k_2 + 1i;  // City.java:453
                                        is_7 = is_8;
                                      }
                                    }
                                    if (!(is_7 < 0i)) {
                                      v7001 = v3811 - 4.0f;
                                      break;
                                    }
                                  }
                                  v7001 = v3811 + ((high_2 - v3811) * day);
                                }
                                }
                                over = z_2 - v7001;  // City.java:598
                                if ((tc_isnan(over) || tc_isnan(0.0f)) || (over > 0.0f)) {
                                  t_3 = t_2 + tc_fmax(tc_fmax(5.0f, 0.004f * t_2), tc_fmax(0.5f * (z_2 - 330.0f), 0.7f * (over - 50.0f)));  // City.java:603
                                  state_4 = state_3;
                                  last_3 = t_2;
                                  jump = 3i; break;
                                } else {
                                  state_4 = 1i;
                                  t_3 = t_2;
                                  last_3 = last_2;
                                  jump = 4i; break;
                                }
                              }
                            }
                          }
                        }
                      }
                    }
                    }
                    if (jump == 3i) {
                      jump = 0i;
                      break;
                    }
                    if (jump == 4i) {
                      jump = 0i;
                      break;
                    }
                    state_4 = 2i;
                    t_3 = t_2;
                    last_3 = last_2;
                  }
                  }
                  i_3 = i_3 + 1i;  // City.java:591
                  state_3 = state_4;
                  t_2 = t_3;
                  last_2 = last_3;
                }
              }
            }
            if (state_3 != 1i) {
              found_7 = -1.0f;
            } else {
              k_3 = 0i;
              a_8 = last_2;
              b_6 = t_2;
              loop {
                if (k_3 >= 7i) {
                  break;
                } else {
                  switch (0i) {
                  default: {
                    m = 0.5f * (a_8 + b_6);  // City.java:611
                    v3864 = oz_1 + (m * dz_2);  // City.java:612
                    v3867 = x0 + ((m * dx_2) * 0.125f);  // City.java:612
                    v3870 = y0 - ((m * dy_2) * 0.125f);  // City.java:612
                    gx_5 = tc_fmax(0.0f, tc_fmin(1398.99f, v3867 - 0.5f));  // City.java:174
                    gy_5 = tc_fmax(0.0f, tc_fmin(1398.99f, v3870 - 0.5f));  // City.java:175
                    ix_5 = tc_f2i(gx_5);  // City.java:176
                    iy_5 = tc_f2i(gy_5);  // City.java:177
                    fx_5 = gx_5 - f32(ix_5);  // City.java:178
                    fy_5 = gy_5 - f32(iy_5);  // City.java:179
                    iy_off_1 = iy_5 * 1400i;  // City.java:180
                    at_8 = iy_off_1 + ix_5;  // City.java:180
                    v3882 = 1.0f - fx_5;  // City.java:181
                    v3889 = 1.0f - fy_5;  // City.java:181
                    v3901 = (((far[u32(at_8)] * v3882) + (far[u32((at_8 + 1i))] * fx_5)) * v3889) + (((far[u32((at_8 + 1400i))] * v3882) + (far[u32(((at_8 + 1400i) + 1i))] * fx_5)) * fy_5);  // City.java:181
                    at_9 = (1960000i + iy_off_1) + ix_5;  // City.java:180
                    high_3 = tc_fmax((((far[u32(at_9)] * v3882) + (far[u32((at_9 + 1i))] * fx_5)) * v3889) + (((far[u32((at_9 + 1400i))] * v3882) + (far[u32(((at_9 + 1400i) + 1i))] * fx_5)) * fy_5), v3901 + far[u32(((3920000i + (max(0i, min(1399i, tc_f2i(v3870))) * 1400i)) + max(0i, min(1399i, tc_f2i(v3867)))))]);  // City.java:486
                    if (!v152) {
                      mx_2 = (v3867 * 8.0f) - 5600.0f;  // City.java:450
                      my_2 = 5600.0f - (v3870 * 8.0f);  // City.java:451
                      k_4 = 0i;
                      is_9 = -1i;
                      loop {
                        if (k_4 >= 3i) {
                          break;
                        } else {
                          v8101 = k_4 != 0i;  // City.java:462
                          if (v8101) {
                            if (k_4 != 1i) {
                              v8564 = 690.0f;
                            } else {
                              v8564 = 2900.0f;
                            }
                          } else {
                            v8564 = -3147.0f;
                          }
                          if ((tc_isnan(abs(mx_2 - v8564)) || tc_isnan(318.0f)) || (abs(mx_2 - v8564) >= 318.0f)) {
                            is_10 = is_9;
                          } else {
                            if (v8101) {
                              if (k_4 != 1i) {
                                v8573 = -1650.0f;
                              } else {
                                v8573 = 320.0f;
                              }
                            } else {
                              v8573 = -1915.0f;
                            }
                            if ((tc_isnan(abs(my_2 - v8573)) || tc_isnan(318.0f)) || (abs(my_2 - v8573) >= 318.0f)) {
                              is_10 = is_9;
                            } else {
                              is_10 = k_4;
                            }
                          }
                          k_4 = k_4 + 1i;  // City.java:453
                          is_9 = is_10;
                        }
                      }
                      if (!(is_9 < 0i)) {
                        v7011 = v3901 - 4.0f;
                        break;
                      }
                    }
                    v7011 = v3901 + ((high_3 - v3901) * day);
                  }
                  }
                  if ((tc_isnan(v3864) || tc_isnan(v7011)) || (v3864 > v7011)) {
                    a_9 = m;
                    b_7 = b_6;
                  } else {
                    a_9 = a_8;
                    b_7 = m;
                  }
                  k_3 = k_3 + 1i;  // City.java:610
                  a_8 = a_9;
                  b_6 = b_7;
                }
              }
              found_7 = b_6;
            }
            t_4 = found_7;
          }
          if ((tc_isnan(t_4) || tc_isnan(0.0f)) || (t_4 >= 0.0f)) {
            t_9 = t_4;
            near = 0i;
          } else {
            if ((tc_isnan(v3582) || tc_isnan(outside)) || (v3582 >= outside)) {
              t_9 = t_4;
              near = 0i;
            } else {
              if (v301) {
                v310 = 0.02f;
              } else {
                v310 = 0.5f;
              }
              v311 = v3582 + v310;  // City.java:974
              if (v154) {
                world_1 = 1i;
              } else {
                world_1 = 0i;
              }
              cells_1 = world_1 * 9000000i;  // City.java:515
              smalls_1 = 27000000i + ((world_1 * 375i) * 375i);  // City.java:516
              bigs_1 = 27421875i + ((world_1 * 47i) * 47i);  // City.java:517
              view_val = view[u32((t0 + 6i))];  // City.java:519
              view_val_1 = view[101u];  // City.java:520
              v3949 = (tc_isnan(view_val) || tc_isnan(0.0f)) || (view_val <= 0.0f);  // City.java:560
              i_4 = 0i;
              state_5 = 0i;
              t_5 = v311;
              found_8 = 0.0f;
              loop {
                if (i_4 >= 3000i) {
                  break;
                } else {
                  if (state_5 != 0i) {
                    break;
                  } else {
                    switch (0i) {
                    default: {
                      switch (0i) {
                      default: {
                        x_3 = v3584 + (t_5 * dx_2);  // City.java:531
                        y_3 = v3585 + (t_5 * ey_1);  // City.java:532
                        z_3 = oz_1 + (t_5 * dz_2);  // City.java:533
                        if (!(x_3 < 1.0f)) {
                          if (!(y_3 < 1.0f)) {
                            if (!(x_3 > 2999.0f)) {
                              if (!(y_3 > 2999.0f)) {
                                if (!((tc_isnan(z_3) || tc_isnan(view_val_1)) || (z_3 <= view_val_1))) {
                                  if (v3586) {
                                    break;
                                  }
                                }
                                if ((tc_isnan(t_5) || tc_isnan(outside)) || (t_5 <= outside)) {
                                  bx_4 = floor(x_3 * 0.015625f) * 64.0f;  // City.java:492
                                  by_4 = floor(y_3 * 0.015625f) * 64.0f;  // City.java:493
                                  if (v3587) {
                                    if (v3588) {
                                      tx_3 = 1.0e9f;
                                    } else {
                                      tx_3 = (bx_4 - x_3) / dx_2;
                                    }
                                  } else {
                                    tx_3 = ((bx_4 + 64.0f) - x_3) / dx_2;
                                  }
                                  if (v3589) {
                                    if (v3590) {
                                      ty_3 = 1.0e9f;
                                    } else {
                                      ty_3 = (by_4 - y_3) / ey_1;
                                    }
                                  } else {
                                    ty_3 = ((by_4 + 64.0f) - y_3) / ey_1;
                                  }
                                  v7025 = tc_fmax(0.0f, tc_fmin(tx_3, ty_3)) + 0.02f;  // City.java:496
                                  low_3 = tc_fmin(z_3, z_3 + (v7025 * dz_2));  // City.java:538
                                  v7028 = tc_f2i(y_3);  // City.java:539
                                  v7029 = v7028 / 64i;  // City.java:539
                                  v7032 = tc_f2i(x_3);  // City.java:539
                                  v7033 = v7032 / 64i;  // City.java:539
                                  if ((tc_isnan(low_3) || tc_isnan(high[u32(((bigs_1 + (v7029 * 47i)) + v7033))])) || (low_3 > high[u32(((bigs_1 + (v7029 * 47i)) + v7033))])) {
                                    out_3 = v7025;
                                    state_6 = state_5;
                                    found_13 = found_8;
                                  } else {
                                    bx_5 = floor(x_3 * 0.125f) * 8.0f;  // City.java:492
                                    by_5 = floor(y_3 * 0.125f) * 8.0f;  // City.java:493
                                    if (v3587) {
                                      if (v3588) {
                                        tx_4 = 1.0e9f;
                                      } else {
                                        tx_4 = (bx_5 - x_3) / dx_2;
                                      }
                                    } else {
                                      tx_4 = ((bx_5 + 8.0f) - x_3) / dx_2;
                                    }
                                    if (v3589) {
                                      if (v3590) {
                                        ty_4 = 1.0e9f;
                                      } else {
                                        ty_4 = (by_5 - y_3) / ey_1;
                                      }
                                    } else {
                                      ty_4 = ((by_5 + 8.0f) - y_3) / ey_1;
                                    }
                                    v7050 = tc_fmax(0.0f, tc_fmin(tx_4, ty_4)) + 0.02f;  // City.java:496
                                    low_4 = tc_fmin(z_3, z_3 + (v7050 * dz_2));  // City.java:541
                                    v7053 = v7028 / 8i;  // City.java:542
                                    v7056 = v7032 / 8i;  // City.java:542
                                    if ((tc_isnan(low_4) || tc_isnan(high[u32(((smalls_1 + (v7053 * 375i)) + v7056))])) || (low_4 > high[u32(((smalls_1 + (v7053 * 375i)) + v7056))])) {
                                      out_3 = v7050;
                                      state_6 = state_5;
                                      found_13 = found_8;
                                    } else {
                                      floor_2 = floor(x_3);  // City.java:492
                                      floor_3 = floor(y_3);  // City.java:493
                                      if (v3587) {
                                        if (v3588) {
                                          tx_5 = 1.0e9f;
                                        } else {
                                          tx_5 = (floor_2 - x_3) / dx_2;
                                        }
                                      } else {
                                        tx_5 = ((floor_2 + 1.0f) - x_3) / dx_2;
                                      }
                                      if (v3589) {
                                        if (v3590) {
                                          ty_5 = 1.0e9f;
                                        } else {
                                          ty_5 = (floor_3 - y_3) / ey_1;
                                        }
                                      } else {
                                        ty_5 = ((floor_3 + 1.0f) - y_3) / ey_1;
                                      }
                                      v7073 = tc_fmax(0.0f, tc_fmin(tx_5, ty_5)) + 0.02f;  // City.java:496
                                      v7075 = z_3 + (v7073 * dz_2);  // City.java:544
                                      low_5 = tc_fmin(z_3, v7075);  // City.java:544
                                      cell_1 = (v7028 * 3000i) + v7032;  // City.java:545
                                      if ((tc_isnan(low_5) || tc_isnan((high[u32((cells_1 + cell_1))] + 0.3f))) || (low_5 > (high[u32((cells_1 + cell_1))] + 0.3f))) {
                                        out_3 = v7073;
                                        state_6 = state_5;
                                        found_13 = found_8;
                                      } else {
                                        switch (0i) {
                                        default: {
                                          gx_6 = tc_fmax(0.0f, tc_fmin(2998.99f, x_3 - 0.5f));  // City.java:174
                                          gy_6 = tc_fmax(0.0f, tc_fmin(2998.99f, y_3 - 0.5f));  // City.java:175
                                          ix_6 = tc_f2i(gx_6);  // City.java:176
                                          iy_6 = tc_f2i(gy_6);  // City.java:177
                                          fx_6 = gx_6 - f32(ix_6);  // City.java:178
                                          fy_6 = gy_6 - f32(iy_6);  // City.java:179
                                          at_10 = (iy_6 * 3000i) + ix_6;  // City.java:180
                                          v3987 = 1.0f - fx_6;  // City.java:181
                                          a_10 = z_3 - ((((ground[u32(at_10)] * v3987) + (ground[u32((at_10 + 1i))] * fx_6)) * (1.0f - fy_6)) + (((ground[u32((at_10 + 3000i))] * v3987) + (ground[u32(((at_10 + 3000i) + 1i))] * fx_6)) * fy_6));  // City.java:548
                                          gx_7 = tc_fmax(0.0f, tc_fmin(2998.99f, (x_3 + (v7073 * dx_2)) - 0.5f));  // City.java:174
                                          gy_7 = tc_fmax(0.0f, tc_fmin(2998.99f, (y_3 + (v7073 * ey_1)) - 0.5f));  // City.java:175
                                          ix_7 = tc_f2i(gx_7);  // City.java:176
                                          iy_7 = tc_f2i(gy_7);  // City.java:177
                                          fx_7 = gx_7 - f32(ix_7);  // City.java:178
                                          fy_7 = gy_7 - f32(iy_7);  // City.java:179
                                          at_11 = (iy_7 * 3000i) + ix_7;  // City.java:180
                                          v4020 = 1.0f - fx_7;  // City.java:181
                                          b_8 = v7075 - ((((ground[u32(at_11)] * v4020) + (ground[u32((at_11 + 1i))] * fx_7)) * (1.0f - fy_7)) + (((ground[u32((at_11 + 3000i))] * v4020) + (ground[u32(((at_11 + 3000i) + 1i))] * fx_7)) * fy_7));  // City.java:549
                                          if (!(a_10 <= 0.0f)) {
                                            if ((tc_isnan(b_8) || tc_isnan(0.0f)) || (b_8 > 0.0f)) {
                                              best_8 = 1.0e9f;
                                              break;
                                            }
                                          }
                                          if ((tc_isnan(a_10) || tc_isnan(0.0f)) || (a_10 > 0.0f)) {
                                            best_7 = t_5 + ((v7073 * a_10) / (a_10 - b_8));
                                          } else {
                                            best_7 = t_5;
                                          }
                                          light[u32((3i * id))] = (-1.0f);  // City.java:552
                                          best_8 = best_7;
                                        }
                                        }
                                        v4048 = t_5 + v7073;  // City.java:556
                                        layer_2 = 0i;
                                        best_9 = best_8;
                                        loop {
                                          if (layer_2 >= 8i) {
                                            break;
                                          } else {
                                            switch (0i) {
                                            default: {
                                              if (!(layer_2 == 8i)) {
                                                switch (0i) {
                                                default: {
                                                  switch (0i) {
                                                  default: {
                                                    if (!(layer_2 == 0i)) {
                                                      if (layer_2 != 1i) {
                                                        if (layer_2 != 2i) {
                                                          if (!((tc_isnan(view[u32(((t0 + layer_2) - 3i))]) || tc_isnan(0.0f)) || (view[u32(((t0 + layer_2) - 3i))] <= 0.0f))) {
                                                            break;
                                                          }
                                                        } else {
                                                          if (!((tc_isnan(view[u32((t0 + 7i))]) || tc_isnan(0.0f)) || (view[u32((t0 + 7i))] <= 0.0f))) {
                                                            break;
                                                          }
                                                        }
                                                      } else {
                                                        if (!((tc_isnan(view[u32((t0 + 6i))]) || tc_isnan(0.0f)) || (view[u32((t0 + 6i))] <= 0.0f))) {
                                                          break;
                                                        }
                                                      }
                                                      v7094 = 0i;
                                                      jump = 5i; break;
                                                    }
                                                  }
                                                  }
                                                  if (jump == 5i) {
                                                    jump = 0i;
                                                    break;
                                                  }
                                                  v7094 = 1i;
                                                }
                                                }
                                                if (v7094 == 0i) {
                                                  best_10 = best_9;
                                                  break;
                                                }
                                              }
                                              what_2 = shapes[u32(((4i + (layer_2 * 9000000i)) + cell_1))];  // City.java:331
                                              if (what_2 == 0i) {
                                                found_12 = 1.0e9f;
                                              } else {
                                                v7096 = what_2 <= 0i;  // City.java:333
                                                if (v7096) {
                                                  what_3 = shapes[u32(((4i + (layer_2 * 9000000i)) + cell_1))];  // City.java:237
                                                  if (what_3 >= 0i) {
                                                    is_13 = what_3;
                                                  } else {
                                                    at_12 = (shapes[0u] - what_3) - 1i;  // City.java:240
                                                    is_11 = shapes[u32(at_12)];  // City.java:241
                                                    many_2 = shapes[u32((at_12 + 1i))];  // City.java:242
                                                    v8108 = cell_1 % 3000i;  // City.java:243
                                                    mx_3 = f32(v8108) + 0.513f;  // City.java:243
                                                    v8111 = cell_1 / 3000i;  // City.java:244
                                                    my_3 = f32(v8111) + 0.507f;  // City.java:244
                                                    dx_4 = x_3 - mx_3;  // City.java:245
                                                    dy_4 = y_3 - my_3;  // City.java:246
                                                    v8114 = at_12 + 2i;  // City.java:249
                                                    i_5 = 0i;
                                                    last_4 = 0.0f;
                                                    loop {
                                                      if (i_5 >= many_2) {
                                                        is_13 = is_11;
                                                        break;
                                                      } else {
                                                        wall_3 = shapes[u32((v8114 + i_5))];  // City.java:249
                                                        w_2 = shapes[2u] + (wall_3 * 7i);  // City.java:250
                                                        ax_4 = forms[u32(w_2)];  // City.java:251
                                                        ay_4 = forms[u32((w_2 + 1i))];  // City.java:252
                                                        bx_6 = forms[u32((w_2 + 2i))] - ax_4;  // City.java:253
                                                        by_6 = forms[u32((w_2 + 3i))] - ay_4;  // City.java:254
                                                        turn_3 = (bx_6 * dy_4) - (by_6 * dx_4);  // City.java:255
                                                        if (turn_3 == 0.0f) {
                                                          last_5 = last_4;
                                                          is_12 = is_11;
                                                        } else {
                                                          v8132 = mx_3 - ax_4;  // City.java:257
                                                          v8134 = my_3 - ay_4;  // City.java:257
                                                          s_3 = ((by_6 * v8132) - (bx_6 * v8134)) / turn_3;  // City.java:257
                                                          along_2 = ((dy_4 * v8132) - (dx_4 * v8134)) / turn_3;  // City.java:258
                                                          if ((tc_isnan(s_3) || tc_isnan(last_4)) || (s_3 <= last_4)) {
                                                            last_5 = last_4;
                                                            is_12 = is_11;
                                                          } else {
                                                            if ((tc_isnan(s_3) || tc_isnan(1.0f)) || (s_3 > 1.0f)) {
                                                              last_5 = last_4;
                                                              is_12 = is_11;
                                                            } else {
                                                              if ((tc_isnan(along_2) || tc_isnan(0.0f)) || (along_2 < 0.0f)) {
                                                                last_5 = last_4;
                                                                is_12 = is_11;
                                                              } else {
                                                                if ((tc_isnan(along_2) || tc_isnan(1.0f)) || (along_2 > 1.0f)) {
                                                                  last_5 = last_4;
                                                                  is_12 = is_11;
                                                                } else {
                                                                  v8146 = shapes[1u] + (2i * wall_3);  // City.java:261
                                                                  if ((tc_isnan(turn_3) || tc_isnan(0.0f)) || (turn_3 <= 0.0f)) {
                                                                    v8148 = 1i;
                                                                  } else {
                                                                    v8148 = 0i;
                                                                  }
                                                                  is_12 = shapes[u32((v8146 + v8148))];  // City.java:261
                                                                  last_5 = s_3;
                                                                }
                                                              }
                                                            }
                                                          }
                                                        }
                                                        i_5 = i_5 + 1i;  // City.java:248
                                                        last_4 = last_5;
                                                        is_11 = is_12;
                                                      }
                                                    }
                                                  }
                                                  now_4 = is_13;
                                                } else {
                                                  now_4 = what_2;
                                                }
                                                if (v7096) {
                                                  at_13 = (shapes[0u] - what_2) - 1i;
                                                } else {
                                                  at_13 = 0i;
                                                }
                                                if (v7096) {
                                                  many_3 = shapes[u32((at_13 + 1i))];
                                                } else {
                                                  many_3 = 0i;
                                                }
                                                v7104 = at_13 + 2i;  // City.java:345
                                                v7105 = layer_2 != 0i;  // City.java:97
                                                v7106 = layer_2 != 1i;  // City.java:101
                                                v7107 = layer_2 != 2i;  // City.java:103
                                                v7108 = layer_2 != 8i;  // City.java:105
                                                v7109 = layer_2 <= 2i;  // City.java:107
                                                step_2 = 0i;
                                                go_5 = 1i;
                                                a_11 = t_5;
                                                wall_4 = -1i;
                                                now_5 = now_4;
                                                before_3 = 0i;
                                                found_9 = 1.0e9f;
                                                loop {
                                                  if (step_2 >= 14i) {
                                                    found_12 = found_9;
                                                    break;
                                                  } else {
                                                    if (go_5 == 0i) {
                                                      found_12 = found_9;
                                                      break;
                                                    } else {
                                                      i_6 = 0i;
                                                      next_2 = v4048;
                                                      through_2 = -1i;
                                                      left_4 = 0i;
                                                      loop {
                                                        if (i_6 >= many_3) {
                                                          break;
                                                        } else {
                                                          switch (0i) {
                                                          default: {
                                                            one_2 = shapes[u32((v7104 + i_6))];  // City.java:345
                                                            w_3 = shapes[2u] + (one_2 * 7i);  // City.java:346
                                                            ax_5 = v3584 - forms[u32(w_3)];  // City.java:347
                                                            ay_5 = v3585 - forms[u32((w_3 + 1i))];  // City.java:348
                                                            bx_7 = forms[u32((w_3 + 2i))] - forms[u32(w_3)];  // City.java:349
                                                            by_7 = forms[u32((w_3 + 3i))] - forms[u32((w_3 + 1i))];  // City.java:350
                                                            turn_4 = (bx_7 * ey_1) - (by_7 * dx_2);  // City.java:351
                                                            if (turn_4 == 0.0f) {
                                                              next_3 = next_2;
                                                              through_3 = through_2;
                                                              left_6 = left_4;
                                                            } else {
                                                              s_4 = ((by_7 * ax_5) - (bx_7 * ay_5)) / turn_4;  // City.java:353
                                                              if (!(s_4 > a_11)) {
                                                                if ((tc_isnan(s_4) || tc_isnan(a_11)) || (s_4 != a_11)) {
                                                                  next_3 = next_2;
                                                                  through_3 = through_2;
                                                                  left_6 = left_4;
                                                                  break;
                                                                } else {
                                                                  if (one_2 <= wall_4) {
                                                                    next_3 = next_2;
                                                                    through_3 = through_2;
                                                                    left_6 = left_4;
                                                                    break;
                                                                  }
                                                                }
                                                              }
                                                              if ((tc_isnan(s_4) || tc_isnan(next_2)) || (s_4 >= next_2)) {
                                                                next_3 = next_2;
                                                                through_3 = through_2;
                                                                left_6 = left_4;
                                                              } else {
                                                                if ((tc_isnan(abs(bx_7)) || tc_isnan(abs(by_7))) || (abs(bx_7) <= abs(by_7))) {
                                                                  along_3 = (ay_5 + (s_4 * ey_1)) / by_7;
                                                                } else {
                                                                  along_3 = (ax_5 + (s_4 * dx_2)) / bx_7;
                                                                }
                                                                if ((tc_isnan(along_3) || tc_isnan((-1.0e-4f))) || (along_3 < (-1.0e-4f))) {
                                                                  next_3 = next_2;
                                                                  through_3 = through_2;
                                                                  left_6 = left_4;
                                                                } else {
                                                                  if ((tc_isnan(along_3) || tc_isnan(1.0001f)) || (along_3 > 1.0001f)) {
                                                                    next_3 = next_2;
                                                                    through_3 = through_2;
                                                                    left_6 = left_4;
                                                                  } else {
                                                                    if ((tc_isnan(turn_4) || tc_isnan(0.0f)) || (turn_4 <= 0.0f)) {
                                                                      left_5 = 0i;
                                                                    } else {
                                                                      left_5 = 1i;
                                                                    }
                                                                    next_3 = s_4;
                                                                    through_3 = one_2;
                                                                    left_6 = left_5;
                                                                  }
                                                                }
                                                              }
                                                            }
                                                          }
                                                          }
                                                          i_6 = i_6 + 1i;  // City.java:344
                                                          next_2 = next_3;
                                                          through_2 = through_3;
                                                          left_4 = left_6;
                                                        }
                                                      }
                                                      if (now_5 <= 0i) {
                                                        go_7 = go_5;
                                                        found_11 = found_9;
                                                      } else {
                                                        switch (0i) {
                                                        default: {
                                                          r_1 = now_5 * 17i;  // City.java:91
                                                          max_9 = tc_fmax(0.0f, tc_fmin(1.0f, (view[u32((t0 + 6i))] - (forms[u32((r_1 + 13i))] * 10.5f)) / 90.0f));  // City.java:43
                                                          v7175 = (max_9 * max_9) * (3.0f - (2.0f * max_9));  // City.java:52
                                                          year_1 = view[u32((t0 + 5i))];  // City.java:93
                                                          step_3 = forms[u32((r_1 + 14i))];  // City.java:94
                                                          came_1 = forms[u32((r_1 + 15i))];  // City.java:95
                                                          if (!v7105) {
                                                            if (!((tc_isnan(step_3) || tc_isnan(0.0f)) || (step_3 <= 0.0f))) {
                                                              v8154 = step_3 - tc_fmin(4.0f, step_3);  // City.java:98
                                                              max_10 = tc_fmax(0.0f, tc_fmin(1.0f, (year_1 - v8154) / (step_3 - v8154)));  // City.java:43
                                                              is_14 = (max_10 * max_10) * (3.0f - (2.0f * max_10));
                                                              break;
                                                            }
                                                          }
                                                          if (!v7105) {
                                                            if (!((tc_isnan(came_1) || tc_isnan(0.0f)) || (came_1 <= 0.0f))) {
                                                              v8165 = came_1 - 1.0f;  // City.java:100
                                                              max_11 = tc_fmax(0.0f, tc_fmin(1.0f, (year_1 - v8165) / (came_1 - v8165)));  // City.java:43
                                                              is_14 = v7175 * ((max_11 * max_11) * (3.0f - (2.0f * max_11)));  // City.java:100
                                                              break;
                                                            }
                                                          }
                                                          if (v7106) {
                                                            if (v7107) {
                                                              if (v7108) {
                                                                if (v7109) {
                                                                  is_14 = v7175;
                                                                } else {
                                                                  is_14 = view[u32(((t0 + layer_2) - 3i))] * (1.0f - v7175);  // City.java:108
                                                                }
                                                              } else {
                                                                is_14 = view[u32((t0 + 8i))];  // City.java:106
                                                              }
                                                            } else {
                                                              is_14 = view[u32((t0 + 7i))];  // City.java:104
                                                            }
                                                          } else {
                                                            v8175 = came_1 - 1.0f;  // City.java:102
                                                            max_12 = tc_fmax(0.0f, tc_fmin(1.0f, (year_1 - v8175) / (came_1 - v8175)));  // City.java:43
                                                            is_14 = v7175 * (1.0f - ((max_12 * max_12) * (3.0f - (2.0f * max_12))));  // City.java:102
                                                          }
                                                        }
                                                        }
                                                        if ((tc_isnan(is_14) || tc_isnan(0.002f)) || (is_14 <= 0.002f)) {
                                                          go_7 = go_5;
                                                          found_11 = found_9;
                                                        } else {
                                                          x_4 = v3584 - forms[u32((r_1 + 3i))];  // City.java:308
                                                          y_4 = v3585 - forms[u32((r_1 + 4i))];  // City.java:309
                                                          z_4 = oz_1 - forms[u32((r_1 + 12i))];  // City.java:310
                                                          steep_3 = forms[u32((r_1 + 5i))];  // City.java:290
                                                          if ((tc_isnan(steep_3) || tc_isnan(0.0f)) || (steep_3 != 0.0f)) {
                                                            if ((tc_isnan(steep_3) || tc_isnan(0.0f)) || (steep_3 <= 0.0f)) {
                                                              v8578 = 3i;
                                                            } else {
                                                              v8578 = 4i;
                                                            }
                                                          } else {
                                                            v8578 = 1i;
                                                          }
                                                          k_5 = 0i;
                                                          b_9 = next_2;
                                                          a_12 = a_11;
                                                          loop {
                                                            if (k_5 >= v8578) {
                                                              break;
                                                            } else {
                                                              steep_4 = forms[u32((r_1 + 5i))];  // City.java:271
                                                              forms_val_2 = forms[u32(r_1)];  // City.java:272
                                                              if ((tc_isnan(steep_4) || tc_isnan(0.0f)) || (steep_4 != 0.0f)) {
                                                                cos_2 = forms[u32((r_1 + 6i))];  // City.java:276
                                                                sin_2 = forms[u32((r_1 + 7i))];  // City.java:277
                                                                u_2 = (x_4 * cos_2) + (y_4 * sin_2);  // City.java:278
                                                                v_2 = (y_4 * cos_2) - (x_4 * sin_2);  // City.java:279
                                                                if ((tc_isnan(steep_4) || tc_isnan(0.0f)) || (steep_4 <= 0.0f)) {
                                                                  if (k_5 != 2i) {
                                                                    v8607 = -steep_4;  // City.java:283
                                                                    forms_val_3 = forms[u32((r_1 + 1i))];  // City.java:283
                                                                    if (k_5 != 0i) {
                                                                      v8611 = -v_2;
                                                                    } else {
                                                                      v8611 = v_2;
                                                                    }
                                                                    v8614 = v8607 * (forms_val_3 + v8611);
                                                                  } else {
                                                                    v8614 = forms[u32((r_1 + 2i))];
                                                                  }
                                                                  h_7 = forms_val_2 + v8614;  // City.java:283
                                                                } else {
                                                                  if (k_5 != 0i) {
                                                                    if (k_5 != 1i) {
                                                                      if (k_5 != 2i) {
                                                                        v8603 = -v_2;
                                                                      } else {
                                                                        v8603 = v_2;
                                                                      }
                                                                    } else {
                                                                      v8603 = -u_2;
                                                                    }
                                                                  } else {
                                                                    v8603 = u_2;
                                                                  }
                                                                  h_7 = forms_val_2 - (steep_4 * v8603);  // City.java:281
                                                                }
                                                              } else {
                                                                h_7 = forms_val_2 + ((forms[u32((r_1 + 1i))] * x_4) + (forms[u32((r_1 + 2i))] * y_4));  // City.java:274
                                                              }
                                                              above_1 = z_4 - (is_14 * h_7);  // City.java:315
                                                              steep_5 = forms[u32((r_1 + 5i))];  // City.java:271
                                                              h_8 = forms[u32(r_1)] * 0.0f;  // City.java:272
                                                              if ((tc_isnan(steep_5) || tc_isnan(0.0f)) || (steep_5 != 0.0f)) {
                                                                cos_3 = forms[u32((r_1 + 6i))];  // City.java:276
                                                                sin_3 = forms[u32((r_1 + 7i))];  // City.java:277
                                                                u_3 = (dx_2 * cos_3) + (ey_1 * sin_3);  // City.java:278
                                                                v_3 = (ey_1 * cos_3) - (dx_2 * sin_3);  // City.java:279
                                                                if ((tc_isnan(steep_5) || tc_isnan(0.0f)) || (steep_5 <= 0.0f)) {
                                                                  if (k_5 != 2i) {
                                                                    v8788 = -steep_5;  // City.java:283
                                                                    v8790 = forms[u32((r_1 + 1i))] * 0.0f;  // City.java:283
                                                                    if (k_5 != 0i) {
                                                                      v8793 = -v_3;
                                                                    } else {
                                                                      v8793 = v_3;
                                                                    }
                                                                    v8796 = v8788 * (v8790 + v8793);
                                                                  } else {
                                                                    v8796 = forms[u32((r_1 + 2i))] * 0.0f;
                                                                  }
                                                                  h_9 = h_8 + v8796;  // City.java:283
                                                                } else {
                                                                  if (k_5 != 0i) {
                                                                    if (k_5 != 1i) {
                                                                      if (k_5 != 2i) {
                                                                        v8783 = -v_3;
                                                                      } else {
                                                                        v8783 = v_3;
                                                                      }
                                                                    } else {
                                                                      v8783 = -u_3;
                                                                    }
                                                                  } else {
                                                                    v8783 = u_3;
                                                                  }
                                                                  h_9 = h_8 - (steep_5 * v8783);  // City.java:281
                                                                }
                                                              } else {
                                                                h_9 = h_8 + ((forms[u32((r_1 + 1i))] * dx_2) + (forms[u32((r_1 + 2i))] * ey_1));  // City.java:274
                                                              }
                                                              rise_1 = dz_2 - (is_14 * h_9);  // City.java:316
                                                              if ((tc_isnan(abs(rise_1)) || tc_isnan(1.0e-7f)) || (abs(rise_1) >= 1.0e-7f)) {
                                                                if ((tc_isnan(rise_1) || tc_isnan(0.0f)) || (rise_1 >= 0.0f)) {
                                                                  b_11 = tc_fmin(b_9, (-above_1) / rise_1);  // City.java:322
                                                                  a_13 = a_12;
                                                                } else {
                                                                  a_13 = tc_fmax(a_12, (-above_1) / rise_1);  // City.java:320
                                                                  b_11 = b_9;
                                                                }
                                                              } else {
                                                                if ((tc_isnan(above_1) || tc_isnan(0.0f)) || (above_1 <= 0.0f)) {
                                                                  b_10 = b_9;
                                                                } else {
                                                                  b_10 = -1.0f;
                                                                }
                                                                b_11 = b_10;
                                                                a_13 = a_12;
                                                              }
                                                              k_5 = k_5 + 1i;  // City.java:314
                                                              b_9 = b_11;
                                                              a_12 = a_13;
                                                            }
                                                          }
                                                          if ((tc_isnan(a_12) || tc_isnan(b_9)) || (a_12 > b_9)) {
                                                            v8201 = 1.0e9f;
                                                          } else {
                                                            v8201 = a_12;
                                                          }
                                                          if ((tc_isnan(v8201) || tc_isnan(best_9)) || (v8201 >= best_9)) {
                                                            found_10 = found_9;
                                                          } else {
                                                            light[u32((3i * id))] = f32((now_5 * 9i) + layer_2);  // City.java:370
                                                            if ((tc_isnan(v8201) || tc_isnan(a_11)) || (v8201 > a_11)) {
                                                              v7198 = -1.0f;
                                                            } else {
                                                              v7198 = f32(wall_4);
                                                            }
                                                            light[u32(((3i * id) + 1i))] = v7198;  // City.java:371
                                                            light[u32(((3i * id) + 2i))] = f32(before_3);  // City.java:372
                                                            found_10 = v8201;
                                                          }
                                                          if ((tc_isnan(v8201) || tc_isnan(1.0e9f)) || (v8201 != 1.0e9f)) {
                                                            go_6 = 0i;
                                                          } else {
                                                            go_6 = 1i;
                                                          }
                                                          go_7 = go_6;
                                                          found_11 = found_10;
                                                        }
                                                      }
                                                      if (through_2 >= 0i) {
                                                        pair_1 = shapes[1u] + (2i * through_2);  // City.java:380
                                                        v7204 = left_4 == 0i;  // City.java:381
                                                        if (v7204) {
                                                          v7205 = 1i;
                                                        } else {
                                                          v7205 = 0i;
                                                        }
                                                        now_6 = shapes[u32((pair_1 + v7205))];  // City.java:381
                                                        if (v7204) {
                                                          v7208 = 0i;
                                                        } else {
                                                          v7208 = 1i;
                                                        }
                                                        switch (0i) {
                                                        default: {
                                                          before_4 = shapes[u32((pair_1 + v7208))];  // City.java:382
                                                          if (!(go_7 == 0i)) {
                                                            if (!((tc_isnan(next_2) || tc_isnan(best_9)) || (next_2 >= best_9))) {
                                                              go_8 = 1i;
                                                              break;
                                                            }
                                                          }
                                                          go_8 = 0i;
                                                        }
                                                        }
                                                        go_9 = go_8;
                                                        a_14 = next_2;
                                                        wall_5 = through_2;
                                                        now_7 = now_6;
                                                        before_5 = before_4;
                                                      } else {
                                                        go_9 = 0i;
                                                        a_14 = a_11;
                                                        wall_5 = wall_4;
                                                        now_7 = now_5;
                                                        before_5 = before_3;
                                                      }
                                                      step_2 = step_2 + 1i;  // City.java:340
                                                      go_5 = go_9;
                                                      a_11 = a_14;
                                                      wall_4 = wall_5;
                                                      now_5 = now_7;
                                                      before_3 = before_5;
                                                      found_9 = found_11;
                                                    }
                                                  }
                                                }
                                              }
                                              best_10 = tc_fmin(best_9, found_12);  // City.java:556
                                            }
                                            }
                                            layer_2 = layer_2 + 1i;  // City.java:554
                                            best_9 = best_10;
                                          }
                                        }
                                        thing_2 = things[u32(cell_1)];  // City.java:559
                                        if (v3949) {
                                          best_13 = best_9;
                                        } else {
                                          if ((thing_2 & 1023i) <= 0i) {
                                            best_13 = best_9;
                                          } else {
                                            if (((thing_2 >> 26u) & 1i) != 0i) {
                                              best_13 = best_9;
                                            } else {
                                              j_1 = 0i;
                                              best_11 = best_9;
                                              loop {
                                                if (j_1 >= 4i) {
                                                  best_13 = best_11;
                                                  break;
                                                } else {
                                                  s_5 = t_5 + (((f32(j_1) + 0.5f) * 0.25f) * v7073);  // City.java:562
                                                  if ((tc_isnan(s_5) || tc_isnan(best_11)) || (s_5 >= best_11)) {
                                                    best_12 = best_11;
                                                  } else {
                                                    switch (0i) {
                                                    default: {
                                                      v4073 = v3584 + (s_5 * dx_2);  // City.java:563
                                                      v4075 = v3585 + (s_5 * ey_1);  // City.java:563
                                                      v4079 = (oz_1 + (s_5 * dz_2)) - ground[u32(cell_1)];  // City.java:563
                                                      thing_3 = things[u32(((max(0i, min(2999i, tc_f2i(v4075))) * 3000i) + max(0i, min(2999i, tc_f2i(v4073)))))];  // City.java:436
                                                      gx_8 = tc_fmax(0.0f, tc_fmin(2998.99f, v4073 - 0.5f));  // City.java:186
                                                      gy_8 = tc_fmax(0.0f, tc_fmin(2998.99f, v4075 - 0.5f));  // City.java:187
                                                      ix_8 = tc_f2i(gx_8);  // City.java:188
                                                      iy_8 = tc_f2i(gy_8);  // City.java:189
                                                      fx_8 = gx_8 - f32(ix_8);  // City.java:190
                                                      fy_8 = gy_8 - f32(iy_8);  // City.java:191
                                                      at_14 = (iy_8 * 3000i) + ix_8;  // City.java:192
                                                      v4101 = 1.0f - fx_8;  // City.java:193
                                                      a_15 = (f32(things[u32(at_14)] & 1023i) * v4101) + (f32(things[u32((at_14 + 1i))] & 1023i) * fx_8);  // City.java:193
                                                      b_12 = (f32(things[u32((at_14 + 3000i))] & 1023i) * v4101) + (f32(things[u32(((at_14 + 3000i) + 1i))] & 1023i) * fx_8);  // City.java:194
                                                      max_13 = tc_fmax(0.0f, tc_fmin(1.0f, (view_val - (f32((thing_3 >> 10u) & 255i) * 10.5f)) / 90.0f));  // City.java:43
                                                      high_4 = (0.25f * ((a_15 * (1.0f - fy_8)) + (b_12 * fy_8))) * ((max_13 * max_13) * (3.0f - (2.0f * max_13)));  // City.java:437
                                                      gx_9 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * v4073) - 0.5f));  // City.java:200
                                                      gy_9 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * v4075) - 0.5f));  // City.java:201
                                                      ix_9 = tc_f2i(gx_9);  // City.java:202
                                                      iy_9 = tc_f2i(gy_9);  // City.java:203
                                                      fx_9 = gx_9 - f32(ix_9);  // City.java:204
                                                      fy_9 = gy_9 - f32(iy_9);  // City.java:205
                                                      at_15 = (108000000i + (iy_9 * 6000i)) + ix_9;  // City.java:206
                                                      v4162 = 1.0f - fx_9;  // City.java:207
                                                      a_16 = (f32((photo[u32(at_15)] >> 16u) & 255i) * v4162) + (f32((photo[u32((at_15 + 1i))] >> 16u) & 255i) * fx_9);  // City.java:207
                                                      b_13 = (f32((photo[u32((at_15 + 6000i))] >> 16u) & 255i) * v4162) + (f32((photo[u32(((at_15 + 6000i) + 1i))] >> 16u) & 255i) * fx_9);  // City.java:208
                                                      v4192 = (((a_16 * (1.0f - fy_9)) + (b_13 * fy_9)) - 128.0f) * 0.0625f;  // City.java:209
                                                      round_1 = high_4 * (0.55f + (0.45f * tc_fmax(0.0f, tc_fmin(1.0f, (-v4192) * 0.7f))));  // City.java:439
                                                      if (!((tc_isnan(v4192) || tc_isnan(0.0f)) || (v4192 >= 0.0f))) {
                                                        if (!(((thing_3 >> 26u) & 1i) != 0i)) {
                                                          if (!((tc_isnan(v4079) || tc_isnan(round_1)) || (v4079 >= round_1))) {
                                                            if (!((tc_isnan(v4079) || tc_isnan((0.28f * high_4))) || (v4079 <= (0.28f * high_4)))) {
                                                              is_15 = 1i;
                                                              break;
                                                            }
                                                          }
                                                        }
                                                      }
                                                      is_15 = 0i;
                                                    }
                                                    }
                                                    if (is_15 == 0i) {
                                                      is_17 = is_15;
                                                    } else {
                                                      switch (0i) {
                                                      default: {
                                                        h_10 = (((tc_f2i(v4073 * 1.3f) * 31i) + tc_f2i((v4079 * 1.3f) + 40.0f)) * 374761393i) + (tc_f2i(v4075 * 1.3f) * 668265263i);  // City.java:56
                                                        h_11 = (h_10 ^ bitcast<i32>(bitcast<u32>(h_10) >> 13u)) * 1274126177i;  // City.java:57
                                                        if (!((tc_isnan((f32((h_11 ^ bitcast<i32>(bitcast<u32>(h_11) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.25f)) || ((f32((h_11 ^ bitcast<i32>(bitcast<u32>(h_11) >> 16u)) & 65535i) * 1.5258789e-5f) <= 0.25f))) {
                                                          h_12 = (((tc_f2i(v4073 * 5.5f) * 31i) + tc_f2i((v4079 * 5.5f) + 40.0f)) * 374761393i) + (tc_f2i(v4075 * 5.5f) * 668265263i);  // City.java:56
                                                          h_13 = (h_12 ^ bitcast<i32>(bitcast<u32>(h_12) >> 13u)) * 1274126177i;  // City.java:57
                                                          if (!((tc_isnan((f32((h_13 ^ bitcast<i32>(bitcast<u32>(h_13) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_13 ^ bitcast<i32>(bitcast<u32>(h_13) >> 16u)) & 65535i) * 1.5258789e-5f) <= 0.45f))) {
                                                            is_16 = 1i;
                                                            break;
                                                          }
                                                        }
                                                        is_16 = 0i;
                                                      }
                                                      }
                                                      is_17 = is_16;
                                                    }
                                                    if (is_17 == 0i) {
                                                      best_12 = best_11;
                                                    } else {
                                                      light[u32((3i * id))] = (-2.0f);  // City.java:565
                                                      best_12 = s_5;
                                                    }
                                                  }
                                                  j_1 = j_1 + 1i;  // City.java:561
                                                  best_11 = best_12;
                                                }
                                              }
                                            }
                                          }
                                        }
                                        if ((tc_isnan(best_13) || tc_isnan(1.0e9f)) || (best_13 >= 1.0e9f)) {
                                          out_3 = v7073;
                                          state_6 = state_5;
                                          found_13 = found_8;
                                        } else {
                                          out_3 = v7073;
                                          state_6 = 1i;
                                          found_13 = best_13;
                                        }
                                      }
                                    }
                                  }
                                  t_6 = t_5 + out_3;  // City.java:576
                                  state_7 = state_6;
                                  found_14 = found_13;
                                  jump = 6i; break;
                                }
                              }
                            }
                          }
                        }
                      }
                      }
                      if (jump == 6i) {
                        jump = 0i;
                        break;
                      }
                      state_7 = 2i;
                      t_6 = t_5;
                      found_14 = found_8;
                    }
                    }
                    i_4 = i_4 + 1i;  // City.java:530
                    state_5 = state_7;
                    t_5 = t_6;
                    found_8 = found_14;
                  }
                }
              }
              if (state_5 != 1i) {
                v4209 = -t_5;
              } else {
                v4209 = tc_fmax(found_8, 0.001f);
              }
              if ((tc_isnan(v4209) || tc_isnan(0.0f)) || (v4209 > 0.0f)) {
                t_9 = v4209;
                near = 1i;
              } else {
                max_14 = tc_fmax(1.0f, -v4209);  // City.java:978
                x0_1 = (ox_1 + 5600.0f) * 0.125f;  // City.java:585
                y0_1 = (5600.0f - oy_1) * 0.125f;  // City.java:586
                v317 = (tc_isnan(dz_2) || tc_isnan(0.0f)) || (dz_2 < 0.0f);  // City.java:595
                i_7 = 0i;
                state_8 = 0i;
                t_7 = max_14;
                last_6 = max_14;
                loop {
                  if (i_7 >= 1100i) {
                    break;
                  } else {
                    if (state_8 != 0i) {
                      break;
                    } else {
                      switch (0i) {
                      default: {
                        switch (0i) {
                        default: {
                          x_5 = x0_1 + ((t_7 * dx_2) * 0.125f);  // City.java:592
                          y_5 = y0_1 - ((t_7 * dy_2) * 0.125f);  // City.java:593
                          z_5 = oz_1 + (t_7 * dz_2);  // City.java:594
                          if (!(t_7 > outside)) {
                            if (!(x_5 < 1.0f)) {
                              if (!(y_5 < 1.0f)) {
                                if (!(x_5 > 1399.0f)) {
                                  if (!(y_5 > 1399.0f)) {
                                    if (!((tc_isnan(z_5) || tc_isnan(330.0f)) || (z_5 <= 330.0f))) {
                                      if (!v317) {
                                        break;
                                      }
                                    }
                                    switch (0i) {
                                    default: {
                                      gx_10 = tc_fmax(0.0f, tc_fmin(1398.99f, x_5 - 0.5f));  // City.java:174
                                      gy_10 = tc_fmax(0.0f, tc_fmin(1398.99f, y_5 - 0.5f));  // City.java:175
                                      ix_10 = tc_f2i(gx_10);  // City.java:176
                                      iy_10 = tc_f2i(gy_10);  // City.java:177
                                      fx_10 = gx_10 - f32(ix_10);  // City.java:178
                                      fy_10 = gy_10 - f32(iy_10);  // City.java:179
                                      iy_off_2 = iy_10 * 1400i;  // City.java:180
                                      at_16 = iy_off_2 + ix_10;  // City.java:180
                                      v4238 = 1.0f - fx_10;  // City.java:181
                                      v4245 = 1.0f - fy_10;  // City.java:181
                                      v4257 = (((far[u32(at_16)] * v4238) + (far[u32((at_16 + 1i))] * fx_10)) * v4245) + (((far[u32((at_16 + 1400i))] * v4238) + (far[u32(((at_16 + 1400i) + 1i))] * fx_10)) * fy_10);  // City.java:181
                                      at_17 = (1960000i + iy_off_2) + ix_10;  // City.java:180
                                      high_5 = tc_fmax((((far[u32(at_17)] * v4238) + (far[u32((at_17 + 1i))] * fx_10)) * v4245) + (((far[u32((at_17 + 1400i))] * v4238) + (far[u32(((at_17 + 1400i) + 1i))] * fx_10)) * fy_10), v4257 + far[u32(((3920000i + (max(0i, min(1399i, tc_f2i(y_5))) * 1400i)) + max(0i, min(1399i, tc_f2i(x_5)))))]);  // City.java:486
                                      if (!v152) {
                                        mx_4 = (x_5 * 8.0f) - 5600.0f;  // City.java:450
                                        my_4 = 5600.0f - (y_5 * 8.0f);  // City.java:451
                                        k_6 = 0i;
                                        is_18 = -1i;
                                        loop {
                                          if (k_6 >= 3i) {
                                            break;
                                          } else {
                                            v8204 = k_6 != 0i;  // City.java:462
                                            if (v8204) {
                                              if (k_6 != 1i) {
                                                v8622 = 690.0f;
                                              } else {
                                                v8622 = 2900.0f;
                                              }
                                            } else {
                                              v8622 = -3147.0f;
                                            }
                                            if ((tc_isnan(abs(mx_4 - v8622)) || tc_isnan(318.0f)) || (abs(mx_4 - v8622) >= 318.0f)) {
                                              is_19 = is_18;
                                            } else {
                                              if (v8204) {
                                                if (k_6 != 1i) {
                                                  v8631 = -1650.0f;
                                                } else {
                                                  v8631 = 320.0f;
                                                }
                                              } else {
                                                v8631 = -1915.0f;
                                              }
                                              if ((tc_isnan(abs(my_4 - v8631)) || tc_isnan(318.0f)) || (abs(my_4 - v8631) >= 318.0f)) {
                                                is_19 = is_18;
                                              } else {
                                                is_19 = k_6;
                                              }
                                            }
                                            k_6 = k_6 + 1i;  // City.java:453
                                            is_18 = is_19;
                                          }
                                        }
                                        if (!(is_18 < 0i)) {
                                          v7276 = v4257 - 4.0f;
                                          break;
                                        }
                                      }
                                      v7276 = v4257 + ((high_5 - v4257) * day);
                                    }
                                    }
                                    over_1 = z_5 - v7276;  // City.java:598
                                    if ((tc_isnan(over_1) || tc_isnan(0.0f)) || (over_1 > 0.0f)) {
                                      t_8 = t_7 + tc_fmax(tc_fmax(5.0f, 0.004f * t_7), tc_fmax(0.5f * (z_5 - 330.0f), 0.7f * (over_1 - 50.0f)));  // City.java:603
                                      state_9 = state_8;
                                      last_7 = t_7;
                                      jump = 7i; break;
                                    } else {
                                      state_9 = 1i;
                                      t_8 = t_7;
                                      last_7 = last_6;
                                      jump = 8i; break;
                                    }
                                  }
                                }
                              }
                            }
                          }
                        }
                        }
                        if (jump == 7i) {
                          jump = 0i;
                          break;
                        }
                        if (jump == 8i) {
                          jump = 0i;
                          break;
                        }
                        state_9 = 2i;
                        t_8 = t_7;
                        last_7 = last_6;
                      }
                      }
                      i_7 = i_7 + 1i;  // City.java:591
                      state_8 = state_9;
                      t_7 = t_8;
                      last_6 = last_7;
                    }
                  }
                }
                if (state_8 != 1i) {
                  found_15 = -1.0f;
                } else {
                  k_7 = 0i;
                  a_17 = last_6;
                  b_14 = t_7;
                  loop {
                    if (k_7 >= 7i) {
                      break;
                    } else {
                      switch (0i) {
                      default: {
                        m_1 = 0.5f * (a_17 + b_14);  // City.java:611
                        v4310 = oz_1 + (m_1 * dz_2);  // City.java:612
                        v4313 = x0_1 + ((m_1 * dx_2) * 0.125f);  // City.java:612
                        v4316 = y0_1 - ((m_1 * dy_2) * 0.125f);  // City.java:612
                        gx_11 = tc_fmax(0.0f, tc_fmin(1398.99f, v4313 - 0.5f));  // City.java:174
                        gy_11 = tc_fmax(0.0f, tc_fmin(1398.99f, v4316 - 0.5f));  // City.java:175
                        ix_11 = tc_f2i(gx_11);  // City.java:176
                        iy_11 = tc_f2i(gy_11);  // City.java:177
                        fx_11 = gx_11 - f32(ix_11);  // City.java:178
                        fy_11 = gy_11 - f32(iy_11);  // City.java:179
                        iy_off_3 = iy_11 * 1400i;  // City.java:180
                        at_18 = iy_off_3 + ix_11;  // City.java:180
                        v4328 = 1.0f - fx_11;  // City.java:181
                        v4335 = 1.0f - fy_11;  // City.java:181
                        v4347 = (((far[u32(at_18)] * v4328) + (far[u32((at_18 + 1i))] * fx_11)) * v4335) + (((far[u32((at_18 + 1400i))] * v4328) + (far[u32(((at_18 + 1400i) + 1i))] * fx_11)) * fy_11);  // City.java:181
                        at_19 = (1960000i + iy_off_3) + ix_11;  // City.java:180
                        high_6 = tc_fmax((((far[u32(at_19)] * v4328) + (far[u32((at_19 + 1i))] * fx_11)) * v4335) + (((far[u32((at_19 + 1400i))] * v4328) + (far[u32(((at_19 + 1400i) + 1i))] * fx_11)) * fy_11), v4347 + far[u32(((3920000i + (max(0i, min(1399i, tc_f2i(v4316))) * 1400i)) + max(0i, min(1399i, tc_f2i(v4313)))))]);  // City.java:486
                        if (!v152) {
                          mx_5 = (v4313 * 8.0f) - 5600.0f;  // City.java:450
                          my_5 = 5600.0f - (v4316 * 8.0f);  // City.java:451
                          k_8 = 0i;
                          is_20 = -1i;
                          loop {
                            if (k_8 >= 3i) {
                              break;
                            } else {
                              v8207 = k_8 != 0i;  // City.java:462
                              if (v8207) {
                                if (k_8 != 1i) {
                                  v8639 = 690.0f;
                                } else {
                                  v8639 = 2900.0f;
                                }
                              } else {
                                v8639 = -3147.0f;
                              }
                              if ((tc_isnan(abs(mx_5 - v8639)) || tc_isnan(318.0f)) || (abs(mx_5 - v8639) >= 318.0f)) {
                                is_21 = is_20;
                              } else {
                                if (v8207) {
                                  if (k_8 != 1i) {
                                    v8648 = -1650.0f;
                                  } else {
                                    v8648 = 320.0f;
                                  }
                                } else {
                                  v8648 = -1915.0f;
                                }
                                if ((tc_isnan(abs(my_5 - v8648)) || tc_isnan(318.0f)) || (abs(my_5 - v8648) >= 318.0f)) {
                                  is_21 = is_20;
                                } else {
                                  is_21 = k_8;
                                }
                              }
                              k_8 = k_8 + 1i;  // City.java:453
                              is_20 = is_21;
                            }
                          }
                          if (!(is_20 < 0i)) {
                            v7286 = v4347 - 4.0f;
                            break;
                          }
                        }
                        v7286 = v4347 + ((high_6 - v4347) * day);
                      }
                      }
                      if ((tc_isnan(v4310) || tc_isnan(v7286)) || (v4310 > v7286)) {
                        a_18 = m_1;
                        b_15 = b_14;
                      } else {
                        a_18 = a_17;
                        b_15 = m_1;
                      }
                      k_7 = k_7 + 1i;  // City.java:610
                      a_17 = a_18;
                      b_14 = b_15;
                    }
                  }
                  found_15 = b_14;
                }
                t_9 = found_15;
                near = 0i;
              }
            }
          }
          if ((tc_isnan(t_9) || tc_isnan(0.0f)) || (t_9 >= 0.0f)) {
            near_1 = near;
            t_10 = t_9;
          } else {
            if (k0 < 0i) {
              near_1 = near;
              t_10 = t_9;
            } else {
              near_1 = 2i;
              t_10 = outside;
            }
          }
          if (near_1 != 2i) {
            k0_2 = -1i;
          } else {
            k0_2 = k0;
          }
          max_15 = tc_fmax(0.0f, tc_fmin(1.0f, dz_2 * 2.2f));  // City.java:43
          v326 = v167 + (v189 * max_15);  // City.java:47
          v328 = v175 + (v198 * max_15);  // City.java:47
          v330 = v183 + (v206 * max_15);  // City.java:47
          if ((tc_isnan(dz_2) || tc_isnan(0.01f)) || (dz_2 <= 0.01f)) {
            r_2 = v326;
            g = v328;
            b_16 = v330;
          } else {
            v333 = dz_2 + 0.12f;  // City.java:997
            cx = dx_2 / v333;  // City.java:997
            cy = dy_2 / v333;  // City.java:998
            v337 = (cx * 1.3f) + 7.0f;  // City.java:999
            v338 = cy * 1.3f;  // City.java:999
            bx_8 = floor(v337);  // City.java:67
            by_8 = floor(v338);  // City.java:68
            fx_12 = v337 - bx_8;  // City.java:69
            fy_12 = v338 - by_8;  // City.java:70
            fx_13 = (fx_12 * fx_12) * (3.0f - (2.0f * fx_12));  // City.java:71
            fy_13 = (fy_12 * fy_12) * (3.0f - (2.0f * fy_12));  // City.java:72
            ix_12 = tc_f2i(bx_8);  // City.java:73
            iy_12 = tc_f2i(by_8);  // City.java:74
            ix_off = ix_12 * 374761393i;  // City.java:56
            iy_off_4 = iy_12 * 668265263i;  // City.java:56
            h_14 = ix_off + iy_off_4;  // City.java:56
            h_15 = (h_14 ^ bitcast<i32>(bitcast<u32>(h_14) >> 13u)) * 1274126177i;  // City.java:57
            v361 = f32((h_15 ^ bitcast<i32>(bitcast<u32>(h_15) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
            v363 = (ix_12 + 1i) * 374761393i;  // City.java:56
            h_16 = v363 + iy_off_4;  // City.java:56
            h_17 = (h_16 ^ bitcast<i32>(bitcast<u32>(h_16) >> 13u)) * 1274126177i;  // City.java:57
            v373 = v361 + (((f32((h_17 ^ bitcast<i32>(bitcast<u32>(h_17) >> 16u)) & 65535i) * 1.5258789e-5f) - v361) * fx_13);  // City.java:47
            v375 = (iy_12 + 1i) * 668265263i;  // City.java:56
            h_18 = ix_off + v375;  // City.java:56
            h_19 = (h_18 ^ bitcast<i32>(bitcast<u32>(h_18) >> 13u)) * 1274126177i;  // City.java:57
            v382 = f32((h_19 ^ bitcast<i32>(bitcast<u32>(h_19) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
            h_20 = v363 + v375;  // City.java:56
            h_21 = (h_20 ^ bitcast<i32>(bitcast<u32>(h_20) >> 13u)) * 1274126177i;  // City.java:57
            v399 = cx * 3.1f;  // City.java:999
            v401 = (cy * 3.1f) + 3.0f;  // City.java:999
            bx_9 = floor(v399);  // City.java:67
            by_9 = floor(v401);  // City.java:68
            fx_14 = v399 - bx_9;  // City.java:69
            fy_14 = v401 - by_9;  // City.java:70
            fx_15 = (fx_14 * fx_14) * (3.0f - (2.0f * fx_14));  // City.java:71
            fy_15 = (fy_14 * fy_14) * (3.0f - (2.0f * fy_14));  // City.java:72
            ix_13 = tc_f2i(bx_9);  // City.java:73
            iy_13 = tc_f2i(by_9);  // City.java:74
            ix_off_1 = ix_13 * 374761393i;  // City.java:56
            iy_off_5 = iy_13 * 668265263i;  // City.java:56
            h_22 = ix_off_1 + iy_off_5;  // City.java:56
            h_23 = (h_22 ^ bitcast<i32>(bitcast<u32>(h_22) >> 13u)) * 1274126177i;  // City.java:57
            v416 = f32((h_23 ^ bitcast<i32>(bitcast<u32>(h_23) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
            v418 = (ix_13 + 1i) * 374761393i;  // City.java:56
            h_24 = v418 + iy_off_5;  // City.java:56
            h_25 = (h_24 ^ bitcast<i32>(bitcast<u32>(h_24) >> 13u)) * 1274126177i;  // City.java:57
            v428 = v416 + (((f32((h_25 ^ bitcast<i32>(bitcast<u32>(h_25) >> 16u)) & 65535i) * 1.5258789e-5f) - v416) * fx_15);  // City.java:47
            v430 = (iy_13 + 1i) * 668265263i;  // City.java:56
            h_26 = ix_off_1 + v430;  // City.java:56
            h_27 = (h_26 ^ bitcast<i32>(bitcast<u32>(h_26) >> 13u)) * 1274126177i;  // City.java:57
            v437 = f32((h_27 ^ bitcast<i32>(bitcast<u32>(h_27) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
            h_28 = v418 + v430;  // City.java:56
            h_29 = (h_28 ^ bitcast<i32>(bitcast<u32>(h_28) >> 13u)) * 1274126177i;  // City.java:57
            v456 = (cx * 7.0f) + 5.0f;  // City.java:999
            v457 = cy * 7.0f;  // City.java:999
            bx_10 = floor(v456);  // City.java:67
            by_10 = floor(v457);  // City.java:68
            fx_16 = v456 - bx_10;  // City.java:69
            fy_16 = v457 - by_10;  // City.java:70
            fx_17 = (fx_16 * fx_16) * (3.0f - (2.0f * fx_16));  // City.java:71
            fy_17 = (fy_16 * fy_16) * (3.0f - (2.0f * fy_16));  // City.java:72
            ix_14 = tc_f2i(bx_10);  // City.java:73
            iy_14 = tc_f2i(by_10);  // City.java:74
            ix_off_2 = ix_14 * 374761393i;  // City.java:56
            iy_off_6 = iy_14 * 668265263i;  // City.java:56
            h_30 = ix_off_2 + iy_off_6;  // City.java:56
            h_31 = (h_30 ^ bitcast<i32>(bitcast<u32>(h_30) >> 13u)) * 1274126177i;  // City.java:57
            v472 = f32((h_31 ^ bitcast<i32>(bitcast<u32>(h_31) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
            v474 = (ix_14 + 1i) * 374761393i;  // City.java:56
            h_32 = v474 + iy_off_6;  // City.java:56
            h_33 = (h_32 ^ bitcast<i32>(bitcast<u32>(h_32) >> 13u)) * 1274126177i;  // City.java:57
            v484 = v472 + (((f32((h_33 ^ bitcast<i32>(bitcast<u32>(h_33) >> 16u)) & 65535i) * 1.5258789e-5f) - v472) * fx_17);  // City.java:47
            v486 = (iy_14 + 1i) * 668265263i;  // City.java:56
            h_34 = ix_off_2 + v486;  // City.java:56
            h_35 = (h_34 ^ bitcast<i32>(bitcast<u32>(h_34) >> 13u)) * 1274126177i;  // City.java:57
            v493 = f32((h_35 ^ bitcast<i32>(bitcast<u32>(h_35) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
            h_36 = v474 + v486;  // City.java:56
            h_37 = (h_36 ^ bitcast<i32>(bitcast<u32>(h_36) >> 13u)) * 1274126177i;  // City.java:57
            v511 = cx * 15.0f;  // City.java:999
            v512 = cy * 15.0f;  // City.java:999
            bx_11 = floor(v511);  // City.java:67
            by_11 = floor(v512);  // City.java:68
            fx_18 = v511 - bx_11;  // City.java:69
            fy_18 = v512 - by_11;  // City.java:70
            fx_19 = (fx_18 * fx_18) * (3.0f - (2.0f * fx_18));  // City.java:71
            fy_19 = (fy_18 * fy_18) * (3.0f - (2.0f * fy_18));  // City.java:72
            ix_15 = tc_f2i(bx_11);  // City.java:73
            iy_15 = tc_f2i(by_11);  // City.java:74
            ix_off_3 = ix_15 * 374761393i;  // City.java:56
            iy_off_7 = iy_15 * 668265263i;  // City.java:56
            h_38 = ix_off_3 + iy_off_7;  // City.java:56
            h_39 = (h_38 ^ bitcast<i32>(bitcast<u32>(h_38) >> 13u)) * 1274126177i;  // City.java:57
            v527 = f32((h_39 ^ bitcast<i32>(bitcast<u32>(h_39) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
            v529 = (ix_15 + 1i) * 374761393i;  // City.java:56
            h_40 = v529 + iy_off_7;  // City.java:56
            h_41 = (h_40 ^ bitcast<i32>(bitcast<u32>(h_40) >> 13u)) * 1274126177i;  // City.java:57
            v539 = v527 + (((f32((h_41 ^ bitcast<i32>(bitcast<u32>(h_41) >> 16u)) & 65535i) * 1.5258789e-5f) - v527) * fx_19);  // City.java:47
            v541 = (iy_15 + 1i) * 668265263i;  // City.java:56
            h_42 = ix_off_3 + v541;  // City.java:56
            h_43 = (h_42 ^ bitcast<i32>(bitcast<u32>(h_42) >> 13u)) * 1274126177i;  // City.java:57
            v548 = f32((h_43 ^ bitcast<i32>(bitcast<u32>(h_43) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
            h_44 = v529 + v541;  // City.java:56
            h_45 = (h_44 ^ bitcast<i32>(bitcast<u32>(h_44) >> 13u)) * 1274126177i;  // City.java:57
            cloud = (((0.5f * (v373 + (((v382 + (((f32((h_21 ^ bitcast<i32>(bitcast<u32>(h_21) >> 16u)) & 65535i) * 1.5258789e-5f) - v382) * fx_13)) - v373) * fy_13))) + (0.27f * (v428 + (((v437 + (((f32((h_29 ^ bitcast<i32>(bitcast<u32>(h_29) >> 16u)) & 65535i) * 1.5258789e-5f) - v437) * fx_15)) - v428) * fy_15)))) + (0.15f * (v484 + (((v493 + (((f32((h_37 ^ bitcast<i32>(bitcast<u32>(h_37) >> 16u)) & 65535i) * 1.5258789e-5f) - v493) * fx_17)) - v484) * fy_17)))) + (0.08f * (v539 + (((v548 + (((f32((h_45 ^ bitcast<i32>(bitcast<u32>(h_45) >> 16u)) & 65535i) * 1.5258789e-5f) - v548) * fx_19)) - v539) * fy_19)));  // City.java:999
            max_16 = tc_fmax(0.0f, tc_fmin(1.0f, (cloud - 0.42f) / 0.30000004f));  // City.java:43
            max_17 = tc_fmax(0.0f, tc_fmin(1.0f, (dz_2 - 0.01f) / 0.14f));  // City.java:43
            is_22 = (((max_16 * max_16) * (3.0f - (2.0f * max_16))) * max_) * ((max_17 * max_17) * (3.0f - (2.0f * max_17)));  // City.java:1000
            max_18 = tc_fmax(0.0f, tc_fmin(1.0f, (cloud - 0.75f) / (-0.3f)));  // City.java:43
            white = v211 * (0.75f + (0.5f * ((max_18 * max_18) * (3.0f - (2.0f * max_18)))));  // City.java:1001
            v594 = is_22 * 0.8f;  // City.java:1002
            r_2 = v326 + ((white - v326) * v594);
            g = v328 + (((white * 0.99f) - v328) * v594);
            b_16 = v330 + (((white * v215) - v330) * v594);
          }
          toward = tc_fmax(0.0f, ((dx_2 * lx) + (dy_2 * ly)) + (dz_2 * lz));  // City.java:1006
          glow = (tc_pow(toward, 24.0f) * 0.35f) * max_1;  // City.java:1007
          r_3 = r_2 + glow;  // City.java:1008
          g_1 = g + (glow * 0.85f);  // City.java:1009
          b_17 = b_16 + (glow * 0.6f);  // City.java:1010
          if (v217) {
            hazeR = v167;
            hazeG = v175;
            hazeB = v183;
            r_4 = r_3;
            g_2 = g_1;
            b_18 = b_17;
          } else {
            switch (0i) {
            default: {
              west = exp((-tc_fmax(0.0f, dz_2)) * 6.0f) * (0.5f - (0.5f * dx_2));  // City.java:1012
              if (!((tc_isnan(dz_2) || tc_isnan(0.1f)) || (dz_2 <= 0.1f))) {
                v629 = dz_2 + 0.3f;  // City.java:1013
                h_46 = ((tc_f2i((dx_2 / v629) * 400.0f) + 9000i) * 374761393i) + ((tc_f2i((dy_2 / v629) * 400.0f) + 9000i) * 668265263i);  // City.java:56
                h_47 = (h_46 ^ bitcast<i32>(bitcast<u32>(h_46) >> 13u)) * 1274126177i;  // City.java:57
                if (!((tc_isnan((f32((h_47 ^ bitcast<i32>(bitcast<u32>(h_47) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.9985f)) || ((f32((h_47 ^ bitcast<i32>(bitcast<u32>(h_47) >> 16u)) & 65535i) * 1.5258789e-5f) <= 0.9985f))) {
                  star = 0.5f;
                  break;
                }
              }
              star = 0.0f;
            }
            }
            dark = 0.05f + (0.35f * r_3);  // City.java:1014
            hazeR = v221;
            hazeG = v225;
            hazeB = v229;
            r_4 = r_3 + (((((0.02f + ((0.55f * west) * dark)) + (0.05f * dark)) + star) - r_3) * night);
            g_2 = g_1 + (((((0.03f + ((0.27f * west) * dark)) + (0.07f * dark)) + star) - g_1) * night);
            b_18 = b_17 + (((((0.075f + ((0.19f * west) * dark)) + (0.12f * dark)) + star) - b_17) * night);
          }
          if ((tc_isnan(t_10) || tc_isnan(0.0f)) || (t_10 <= 0.0f)) {
            mirror_5 = 0.0f;
            r_17 = r_4;
            g_12 = g_2;
            b_65 = b_18;
            nx_15 = 0.0f;
            ny_16 = 0.0f;
            nz_6 = 1.0f;
            matteR_2 = matteR;
            matteG_2 = matteG;
            matteB_2 = matteB;
            first_1 = first;
            faces_2 = faces;
          } else {
            x_6 = ox_1 + (t_10 * dx_2);  // City.java:1028
            y_6 = oy_1 + (t_10 * dy_2);  // City.java:1029
            z_6 = oz_1 + (t_10 * dz_2);  // City.java:1030
            v696 = way + t_10;  // City.java:1031
            pixel = v696 / focal;  // City.java:1031
            v697 = near_1 <= 0i;  // City.java:1044
            if (v697) {
              switch (0i) {
              default: {
                cx_1 = (x_6 + 5600.0f) * 0.125f;  // City.java:1289
                cy_1 = (5600.0f - y_6) * 0.125f;  // City.java:1290
                v2961 = cx_1 - 1.0f;  // City.java:1292
                gx_32 = tc_fmax(0.0f, tc_fmin(1398.99f, v2961 - 0.5f));  // City.java:174
                gy_32 = tc_fmax(0.0f, tc_fmin(1398.99f, cy_1 - 0.5f));  // City.java:175
                ix_49 = tc_f2i(gx_32);  // City.java:176
                iy_49 = tc_f2i(gy_32);  // City.java:177
                fx_66 = gx_32 - f32(ix_49);  // City.java:178
                fy_66 = gy_32 - f32(iy_49);  // City.java:179
                iy_off_23 = iy_49 * 1400i;  // City.java:180
                at_48 = iy_off_23 + ix_49;  // City.java:180
                v2973 = 1.0f - fx_66;  // City.java:181
                v2980 = 1.0f - fy_66;  // City.java:181
                v2992 = (((far[u32(at_48)] * v2973) + (far[u32((at_48 + 1i))] * fx_66)) * v2980) + (((far[u32((at_48 + 1400i))] * v2973) + (far[u32(((at_48 + 1400i) + 1i))] * fx_66)) * fy_66);  // City.java:181
                v2994 = 1960000i + iy_off_23;  // City.java:180
                at_49 = v2994 + ix_49;  // City.java:180
                v3021 = 3920000i + (max(0i, min(1399i, tc_f2i(cy_1))) * 1400i);  // City.java:480
                high_7 = tc_fmax((((far[u32(at_49)] * v2973) + (far[u32((at_49 + 1i))] * fx_66)) * v2980) + (((far[u32((at_49 + 1400i))] * v2973) + (far[u32(((at_49 + 1400i) + 1i))] * fx_66)) * fy_66), v2992 + far[u32((v3021 + max(0i, min(1399i, tc_f2i(v2961)))))]);  // City.java:486
                if (!v152) {
                  mx_6 = (v2961 * 8.0f) - 5600.0f;  // City.java:450
                  my_6 = 5600.0f - (cy_1 * 8.0f);  // City.java:451
                  k_14 = 0i;
                  is_32 = -1i;
                  loop {
                    if (k_14 >= 3i) {
                      break;
                    } else {
                      v7539 = k_14 != 0i;  // City.java:462
                      if (v7539) {
                        if (k_14 != 1i) {
                          v8362 = 690.0f;
                        } else {
                          v8362 = 2900.0f;
                        }
                      } else {
                        v8362 = -3147.0f;
                      }
                      if ((tc_isnan(abs(mx_6 - v8362)) || tc_isnan(318.0f)) || (abs(mx_6 - v8362) >= 318.0f)) {
                        is_33 = is_32;
                      } else {
                        if (v7539) {
                          if (k_14 != 1i) {
                            v8371 = -1650.0f;
                          } else {
                            v8371 = 320.0f;
                          }
                        } else {
                          v8371 = -1915.0f;
                        }
                        if ((tc_isnan(abs(my_6 - v8371)) || tc_isnan(318.0f)) || (abs(my_6 - v8371) >= 318.0f)) {
                          is_33 = is_32;
                        } else {
                          is_33 = k_14;
                        }
                      }
                      k_14 = k_14 + 1i;  // City.java:453
                      is_32 = is_33;
                    }
                  }
                  if (!(is_32 < 0i)) {
                    v6075 = v2992 - 4.0f;
                    break;
                  }
                }
                v6075 = v2992 + ((high_7 - v2992) * day);
              }
              }
              switch (0i) {
              default: {
                v6076 = cx_1 + 1.0f;  // City.java:1292
                gx_33 = tc_fmax(0.0f, tc_fmin(1398.99f, v6076 - 0.5f));  // City.java:174
                ix_50 = tc_f2i(gx_33);  // City.java:176
                fx_67 = gx_33 - f32(ix_50);  // City.java:178
                at_50 = iy_off_23 + ix_50;  // City.java:180
                v6082 = 1.0f - fx_67;  // City.java:181
                v6100 = (((far[u32(at_50)] * v6082) + (far[u32((at_50 + 1i))] * fx_67)) * v2980) + (((far[u32((at_50 + 1400i))] * v6082) + (far[u32(((at_50 + 1400i) + 1i))] * fx_67)) * fy_66);  // City.java:181
                at_51 = v2994 + ix_50;  // City.java:180
                high_8 = tc_fmax((((far[u32(at_51)] * v6082) + (far[u32((at_51 + 1i))] * fx_67)) * v2980) + (((far[u32((at_51 + 1400i))] * v6082) + (far[u32(((at_51 + 1400i) + 1i))] * fx_67)) * fy_66), v6100 + far[u32((v3021 + max(0i, min(1399i, tc_f2i(v6076)))))]);  // City.java:486
                if (!v152) {
                  mx_7 = (v6076 * 8.0f) - 5600.0f;  // City.java:450
                  my_7 = 5600.0f - (cy_1 * 8.0f);  // City.java:451
                  k_15 = 0i;
                  is_34 = -1i;
                  loop {
                    if (k_15 >= 3i) {
                      break;
                    } else {
                      v8356 = k_15 != 0i;  // City.java:462
                      if (v8356) {
                        if (k_15 != 1i) {
                          v8671 = 690.0f;
                        } else {
                          v8671 = 2900.0f;
                        }
                      } else {
                        v8671 = -3147.0f;
                      }
                      if ((tc_isnan(abs(mx_7 - v8671)) || tc_isnan(318.0f)) || (abs(mx_7 - v8671) >= 318.0f)) {
                        is_35 = is_34;
                      } else {
                        if (v8356) {
                          if (k_15 != 1i) {
                            v8680 = -1650.0f;
                          } else {
                            v8680 = 320.0f;
                          }
                        } else {
                          v8680 = -1915.0f;
                        }
                        if ((tc_isnan(abs(my_7 - v8680)) || tc_isnan(318.0f)) || (abs(my_7 - v8680) >= 318.0f)) {
                          is_35 = is_34;
                        } else {
                          is_35 = k_15;
                        }
                      }
                      k_15 = k_15 + 1i;  // City.java:453
                      is_34 = is_35;
                    }
                  }
                  if (!(is_34 < 0i)) {
                    v7472 = v6100 - 4.0f;
                    break;
                  }
                }
                v7472 = v6100 + ((high_8 - v6100) * day);
              }
              }
              switch (0i) {
              default: {
                nx_10 = (v6075 - v7472) * 0.0625f;  // City.java:1292
                v7475 = cy_1 + 1.0f;  // City.java:1293
                gx_34 = tc_fmax(0.0f, tc_fmin(1398.99f, cx_1 - 0.5f));  // City.java:174
                gy_33 = tc_fmax(0.0f, tc_fmin(1398.99f, v7475 - 0.5f));  // City.java:175
                ix_51 = tc_f2i(gx_34);  // City.java:176
                iy_50 = tc_f2i(gy_33);  // City.java:177
                fx_68 = gx_34 - f32(ix_51);  // City.java:178
                fy_67 = gy_33 - f32(iy_50);  // City.java:179
                iy_off_24 = iy_50 * 1400i;  // City.java:180
                at_52 = iy_off_24 + ix_51;  // City.java:180
                v7485 = 1.0f - fx_68;  // City.java:181
                v7492 = 1.0f - fy_67;  // City.java:181
                v7504 = (((far[u32(at_52)] * v7485) + (far[u32((at_52 + 1i))] * fx_68)) * v7492) + (((far[u32((at_52 + 1400i))] * v7485) + (far[u32(((at_52 + 1400i) + 1i))] * fx_68)) * fy_67);  // City.java:181
                at_53 = (1960000i + iy_off_24) + ix_51;  // City.java:180
                max_48 = max(0i, min(1399i, tc_f2i(cx_1)));  // City.java:480
                high_9 = tc_fmax((((far[u32(at_53)] * v7485) + (far[u32((at_53 + 1i))] * fx_68)) * v7492) + (((far[u32((at_53 + 1400i))] * v7485) + (far[u32(((at_53 + 1400i) + 1i))] * fx_68)) * fy_67), v7504 + far[u32(((3920000i + (max(0i, min(1399i, tc_f2i(v7475))) * 1400i)) + max_48))]);  // City.java:486
                if (!v152) {
                  mx_8 = (cx_1 * 8.0f) - 5600.0f;  // City.java:450
                  my_8 = 5600.0f - (v7475 * 8.0f);  // City.java:451
                  k_16 = 0i;
                  is_36 = -1i;
                  loop {
                    if (k_16 >= 3i) {
                      break;
                    } else {
                      v8665 = k_16 != 0i;  // City.java:462
                      if (v8665) {
                        if (k_16 != 1i) {
                          v8808 = 690.0f;
                        } else {
                          v8808 = 2900.0f;
                        }
                      } else {
                        v8808 = -3147.0f;
                      }
                      if ((tc_isnan(abs(mx_8 - v8808)) || tc_isnan(318.0f)) || (abs(mx_8 - v8808) >= 318.0f)) {
                        is_37 = is_36;
                      } else {
                        if (v8665) {
                          if (k_16 != 1i) {
                            v8817 = -1650.0f;
                          } else {
                            v8817 = 320.0f;
                          }
                        } else {
                          v8817 = -1915.0f;
                        }
                        if ((tc_isnan(abs(my_8 - v8817)) || tc_isnan(318.0f)) || (abs(my_8 - v8817) >= 318.0f)) {
                          is_37 = is_36;
                        } else {
                          is_37 = k_16;
                        }
                      }
                      k_16 = k_16 + 1i;  // City.java:453
                      is_36 = is_37;
                    }
                  }
                  if (!(is_36 < 0i)) {
                    v8298 = v7504 - 4.0f;
                    break;
                  }
                }
                v8298 = v7504 + ((high_9 - v7504) * day);
              }
              }
              switch (0i) {
              default: {
                v8299 = cy_1 - 1.0f;  // City.java:1293
                gy_34 = tc_fmax(0.0f, tc_fmin(1398.99f, v8299 - 0.5f));  // City.java:175
                iy_51 = tc_f2i(gy_34);  // City.java:177
                fy_68 = gy_34 - f32(iy_51);  // City.java:179
                iy_off_25 = iy_51 * 1400i;  // City.java:180
                at_54 = iy_off_25 + ix_51;  // City.java:180
                v8312 = 1.0f - fy_68;  // City.java:181
                v8324 = (((far[u32(at_54)] * v7485) + (far[u32((at_54 + 1i))] * fx_68)) * v8312) + (((far[u32((at_54 + 1400i))] * v7485) + (far[u32(((at_54 + 1400i) + 1i))] * fx_68)) * fy_68);  // City.java:181
                at_55 = (1960000i + iy_off_25) + ix_51;  // City.java:180
                high_10 = tc_fmax((((far[u32(at_55)] * v7485) + (far[u32((at_55 + 1i))] * fx_68)) * v8312) + (((far[u32((at_55 + 1400i))] * v7485) + (far[u32(((at_55 + 1400i) + 1i))] * fx_68)) * fy_68), v8324 + far[u32(((3920000i + (max(0i, min(1399i, tc_f2i(v8299))) * 1400i)) + max_48))]);  // City.java:486
                if (!v152) {
                  mx_9 = (cx_1 * 8.0f) - 5600.0f;  // City.java:450
                  my_9 = 5600.0f - (v8299 * 8.0f);  // City.java:451
                  k_17 = 0i;
                  is_38 = -1i;
                  loop {
                    if (k_17 >= 3i) {
                      break;
                    } else {
                      v8802 = k_17 != 0i;  // City.java:462
                      if (v8802) {
                        if (k_17 != 1i) {
                          v8858 = 690.0f;
                        } else {
                          v8858 = 2900.0f;
                        }
                      } else {
                        v8858 = -3147.0f;
                      }
                      if ((tc_isnan(abs(mx_9 - v8858)) || tc_isnan(318.0f)) || (abs(mx_9 - v8858) >= 318.0f)) {
                        is_39 = is_38;
                      } else {
                        if (v8802) {
                          if (k_17 != 1i) {
                            v8867 = -1650.0f;
                          } else {
                            v8867 = 320.0f;
                          }
                        } else {
                          v8867 = -1915.0f;
                        }
                        if ((tc_isnan(abs(my_9 - v8867)) || tc_isnan(318.0f)) || (abs(my_9 - v8867) >= 318.0f)) {
                          is_39 = is_38;
                        } else {
                          is_39 = k_17;
                        }
                      }
                      k_17 = k_17 + 1i;  // City.java:453
                      is_38 = is_39;
                    }
                  }
                  if (!(is_38 < 0i)) {
                    v8660 = v8324 - 4.0f;
                    break;
                  }
                }
                v8660 = v8324 + ((high_10 - v8324) * day);
              }
              }
              switch (0i) {
              default: {
                ny_11 = (v8298 - v8660) * 0.0625f;  // City.java:1293
                inX = cx_1 + (0.02f * dx_2);  // City.java:1295
                inY = cy_1 - (0.02f * dy_2);  // City.java:1296
                if (!v152) {
                  if (!((tc_isnan(far[u32(((3920000i + (max(0i, min(1399i, tc_f2i(inY))) * 1400i)) + max(0i, min(1399i, tc_f2i(inX)))))]) || tc_isnan(0.0f)) || (far[u32(((3920000i + (max(0i, min(1399i, tc_f2i(inY))) * 1400i)) + max(0i, min(1399i, tc_f2i(inX)))))] <= 0.0f))) {
                    house = 1i;
                    break;
                  }
                }
                house = 0i;
              }
              }
              if (house == 0i) {
                nz_3 = 1.0f;
                nx_12 = nx_10;
                ny_13 = ny_11;
              } else {
                at_56 = iy_off_23 + ix_51;  // City.java:180
                if ((tc_isnan(z_6) || tc_isnan(((((((far[u32(at_56)] * v7485) + (far[u32((at_56 + 1i))] * fx_68)) * v2980) + (((far[u32((at_56 + 1400i))] * v7485) + (far[u32(((at_56 + 1400i) + 1i))] * fx_68)) * fy_66)) + (far[u32(((3920000i + (max(0i, min(1399i, tc_f2i(inY))) * 1400i)) + max(0i, min(1399i, tc_f2i(inX)))))] * day)) - 0.4f))) || (z_6 >= ((((((far[u32(at_56)] * v7485) + (far[u32((at_56 + 1i))] * fx_68)) * v2980) + (((far[u32((at_56 + 1400i))] * v7485) + (far[u32(((at_56 + 1400i) + 1i))] * fx_68)) * fy_66)) + (far[u32(((3920000i + (max(0i, min(1399i, tc_f2i(inY))) * 1400i)) + max(0i, min(1399i, tc_f2i(inX)))))] * day)) - 0.4f))) {
                  nz_3 = 1.0f;
                  nx_12 = 0.0f;
                  ny_13 = 0.0f;
                } else {
                  v3078 = (tc_isnan(dx_2) || tc_isnan(0.0f)) || (dx_2 <= 0.0f);  // City.java:1302
                  if (v3078) {
                    sideX = 1.0f - (inX - floor(inX));
                  } else {
                    sideX = inX - floor(inX);
                  }
                  if ((tc_isnan(dy_2) || tc_isnan(0.0f)) || (dy_2 >= 0.0f)) {
                    sideY = 1.0f - (inY - floor(inY));
                  } else {
                    sideY = inY - floor(inY);
                  }
                  if ((tc_isnan((sideX * abs_1)) || tc_isnan((sideY * abs_))) || ((sideX * abs_1) >= (sideY * abs_))) {
                    east = 0i;
                  } else {
                    east = 1i;
                  }
                  v3093 = east == 0i;  // City.java:1305
                  if (v3093) {
                    nx_11 = 0.0f;
                  } else {
                    if (v3078) {
                      nx_11 = 1.0f;
                    } else {
                      nx_11 = -1.0f;
                    }
                  }
                  if (v3093) {
                    if ((tc_isnan(dy_2) || tc_isnan(0.0f)) || (dy_2 <= 0.0f)) {
                      ny_12 = 1.0f;
                    } else {
                      ny_12 = -1.0f;
                    }
                  } else {
                    ny_12 = 0.0f;
                  }
                  nz_3 = 0.0f;
                  nx_12 = nx_11;
                  ny_13 = ny_12;
                }
              }
              one_9 = inverseSqrt(((nz_3 * nz_3) + (nx_12 * nx_12)) + (ny_13 * ny_13));  // City.java:1310
              nx_13 = nx_12 * one_9;  // City.java:1311
              ny_14 = ny_13 * one_9;  // City.java:1312
              nz_4 = nz_3 * one_9;  // City.java:1313
              k_18 = 0i;
              white_3 = 0.0f;
              all_15 = 0.0f;
              loop {
                v6128 = k_18 >= 3i;  // City.java:651
                if (v6128) {
                  break;
                } else {
                  is_40 = view[u32((v230 + k_18))];  // City.java:652
                  if ((tc_isnan(is_40) || tc_isnan(0.0f)) || (is_40 <= 0.0f)) {
                    white_4 = white_3;
                    all_16 = all_15;
                  } else {
                    if (k_18 != 4i) {
                      v6133 = 0i;
                    } else {
                      v6133 = 1960000i;
                    }
                    if (v6128) {
                      v6137 = 24i;
                    } else {
                      v6137 = 16i - (8i * k_18);
                    }
                    at_57 = (v6133 + iy_off_23) + ix_51;  // City.java:641
                    a_41 = (f32((farPhoto[u32(at_57)] >> (u32(v6137) & 31u)) & 255i) * v7485) + (f32((farPhoto[u32((at_57 + 1i))] >> (u32(v6137) & 31u)) & 255i) * fx_68);  // City.java:642
                    b_47 = (f32((farPhoto[u32((at_57 + 1400i))] >> (u32(v6137) & 31u)) & 255i) * v7485) + (f32((farPhoto[u32(((at_57 + 1400i) + 1i))] >> (u32(v6137) & 31u)) & 255i) * fx_68);  // City.java:643
                    v6171 = ((a_41 * v2980) + (b_47 * fy_66)) / 255.0f;  // City.java:644
                    if (k_18 != 2i) {
                      if (k_18 <= 2i) {
                        v6177 = v6171;
                      } else {
                        v6177 = v6171 * v6171;
                      }
                    } else {
                      v6177 = (v6171 * v6171) * v6171;
                    }
                    white_4 = white_3 + (is_40 * v6177);  // City.java:655
                    all_16 = all_15 + is_40;  // City.java:656
                  }
                  k_18 = k_18 + 1i;  // City.java:651
                  white_3 = white_4;
                  all_15 = all_16;
                }
              }
              if ((tc_isnan(all_15) || tc_isnan(0.0f)) || (all_15 <= 0.0f)) {
                v6182 = 1.0f;
              } else {
                v6182 = (white_3 + 1.0f) - all_15;
              }
              v6186 = 1.0f + ((v6182 - 1.0f) * 0.3f);  // City.java:47
              v6191 = (0.035f + (0.765f * v6186)) * v249;  // City.java:1316
              at_58 = v2994 + ix_51;  // City.java:641
              a_42 = (f32((farPhoto[u32(at_58)] >> 16u) & 255i) * v7485) + (f32((farPhoto[u32((at_58 + 1i))] >> 16u) & 255i) * fx_68);  // City.java:642
              b_48 = (f32((farPhoto[u32((at_58 + 1400i))] >> 16u) & 255i) * v7485) + (f32((farPhoto[u32(((at_58 + 1400i) + 1i))] >> 16u) & 255i) * fx_68);  // City.java:643
              v6225 = ((a_42 * v2980) + (b_48 * fy_66)) / 255.0f;  // City.java:644
              v6226 = v6225 * v6225;  // City.java:631
              v6238 = v6191 + (((((0.8f * v6226) / (1.0f + ((1.1f * v6226) * v6226))) + 0.072f) - v6191) * day);  // City.java:47
              v6243 = (0.026f + (0.694f * v6186)) * v249;  // City.java:1317
              a_43 = (f32((farPhoto[u32(at_58)] >> 8u) & 255i) * v7485) + (f32((farPhoto[u32((at_58 + 1i))] >> 8u) & 255i) * fx_68);  // City.java:642
              b_49 = (f32((farPhoto[u32((at_58 + 1400i))] >> 8u) & 255i) * v7485) + (f32((farPhoto[u32(((at_58 + 1400i) + 1i))] >> 8u) & 255i) * fx_68);  // City.java:643
              v6267 = ((a_43 * v2980) + (b_49 * fy_66)) / 255.0f;  // City.java:644
              v6268 = v6267 * v6267;  // City.java:631
              v6278 = v6243 + (((((0.8f * v6268) / (1.0f + ((1.1f * v6268) * v6268))) + 0.076f) - v6243) * day);  // City.java:47
              v6282 = (0.02f + (0.53000003f * v6186)) * v249;  // City.java:1318
              a_44 = (f32(farPhoto[u32(at_58)] & 255i) * v7485) + (f32(farPhoto[u32((at_58 + 1i))] & 255i) * fx_68);  // City.java:642
              b_50 = (f32(farPhoto[u32((at_58 + 1400i))] & 255i) * v7485) + (f32(farPhoto[u32(((at_58 + 1400i) + 1i))] & 255i) * fx_68);  // City.java:643
              v6302 = ((a_44 * v2980) + (b_50 * fy_66)) / 255.0f;  // City.java:644
              v6303 = v6302 * v6302;  // City.java:631
              v6313 = v6282 + (((((0.8f * v6303) / (1.0f + ((1.1f * v6303) * v6303))) + 0.06f) - v6282) * day);  // City.java:47
              h_182 = (tc_f2i(cx_1 * 3.0f) * 374761393i) + (tc_f2i(cy_1 * 3.0f) * 668265263i);  // City.java:56
              h_183 = (h_182 ^ bitcast<i32>(bitcast<u32>(h_182) >> 13u)) * 1274126177i;  // City.java:57
              if ((tc_isnan((f32((h_183 ^ bitcast<i32>(bitcast<u32>(h_183) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.93f)) || ((f32((h_183 ^ bitcast<i32>(bitcast<u32>(h_183) >> 16u)) & 65535i) * 1.5258789e-5f) <= 0.93f)) {
                v3102 = 0.01f;
              } else {
                v3102 = 0.35f;
              }
              shine_3 = v250 * v3102;  // City.java:1319
              nx_14 = nx_13;
              ny_15 = ny_14;
              nz_5 = nz_4;
              sunny_3 = 1.0f;
              leanX_3 = 0.0f;
              leanY_3 = 0.0f;
              leanZ_3 = 0.0f;
              kind_2 = 0i;
              wallish_2 = 0.0f;
              floor_10 = z_6;
              now_12 = day;
              open_5 = 1.0f;
              real_1 = max_1;
              mirror_4 = 0.0f;
              r_13 = v6238;
              g_9 = v6278;
              b_51 = v6313;
            } else {
              v698 = k0_2 >= 0i;  // City.java:471
              if (v698) {
                if (k0_2 != 0i) {
                  if (k0_2 != 1i) {
                    v7296 = 690.0f;
                  } else {
                    v7296 = 2900.0f;
                  }
                } else {
                  v7296 = -3147.0f;
                }
                v4386 = (((x_6 - v7296) + 320.0f) + 100.0f) + f32(k0_2 * 700i);
              } else {
                v4386 = x_6 + 1500.0f;
              }
              if (v698) {
                if (k0_2 != 0i) {
                  if (k0_2 != 1i) {
                    v8213 = -1650.0f;
                  } else {
                    v8213 = 320.0f;
                  }
                } else {
                  v8213 = -1915.0f;
                }
                v7290 = ((v8213 + 320.0f) + 100.0f) - y_6;
              } else {
                v7290 = 1500.0f - y_6;
              }
              v7291 = k0_2 < 0i;  // City.java:1047
              if (v7291) {
                here_1 = 0i;
              } else {
                here_1 = 9000000i;
              }
              met = tc_f2i(light[u32((3i * id))]);  // City.java:1048
              wall_6 = tc_f2i(light[u32(((3i * id) + 1i))]);  // City.java:1049
              before_6 = tc_f2i(light[u32(((3i * id) + 2i))]);  // City.java:1050
              v703 = met >= 0i;  // City.java:1051
              if (v703) {
                layer_3 = met % 9i;  // City.java:1051
              } else {
                layer_3 = 0i;
              }
              if (v703) {
                roof = met / 9i;  // City.java:1052
              } else {
                roof = 0i;
              }
              gx_12 = tc_fmax(0.0f, tc_fmin(2998.99f, v4386 - 0.5f));  // City.java:174
              gy_12 = tc_fmax(0.0f, tc_fmin(2998.99f, v7290 - 0.5f));  // City.java:175
              ix_16 = tc_f2i(gx_12);  // City.java:176
              iy_16 = tc_f2i(gy_12);  // City.java:177
              fx_20 = gx_12 - f32(ix_16);  // City.java:178
              fy_20 = gy_12 - f32(iy_16);  // City.java:179
              iy_off_8 = iy_16 * 3000i;  // City.java:180
              v715 = here_1 + iy_off_8;  // City.java:180
              at_20 = v715 + ix_16;  // City.java:180
              v718 = 1.0f - fx_20;  // City.java:181
              v725 = 1.0f - fy_20;  // City.java:181
              v737 = (((ground[u32(at_20)] * v718) + (ground[u32((at_20 + 1i))] * fx_20)) * v725) + (((ground[u32((at_20 + 3000i))] * v718) + (ground[u32(((at_20 + 3000i) + 1i))] * fx_20)) * fy_20);  // City.java:181
              if (v7291) {
                max_19 = tc_fmax(0.0f, tc_fmin(1.0f, (reach - (f32((things[u32(((max(0i, min(2999i, tc_f2i(v7290))) * 3000i) + max(0i, min(2999i, tc_f2i(v4386)))))] >> 10u) & 255i) * 10.5f)) / 90.0f));  // City.java:43
                now_8 = (max_19 * max_19) * (3.0f - (2.0f * max_19));
              } else {
                now_8 = 1.0f;
              }
              if (met != (-2i)) {
                if (met < 0i) {
                  now_10 = now_8;
                  kind_1 = 0i;
                } else {
                  if (layer_3 != 8i) {
                    if (layer_3 <= 2i) {
                      if (layer_3 != 1i) {
                        if (layer_3 != 2i) {
                          if ((tc_isnan(forms[u32(((roof * 17i) + 14i))]) || tc_isnan(0.0f)) || (forms[u32(((roof * 17i) + 14i))] <= 0.0f)) {
                            kind = 3i;
                          } else {
                            kind = 2i;
                          }
                        } else {
                          kind = 6i;
                        }
                      } else {
                        kind = 5i;
                      }
                    } else {
                      kind = (10i + layer_3) - 3i;
                    }
                  } else {
                    kind = 3i;
                  }
                  switch (0i) {
                  default: {
                    if (!(kind == 2i)) {
                      if (kind < 10i) {
                        now_9 = 1.0f;
                        break;
                      }
                    }
                    now_9 = now_8;
                  }
                  }
                  now_10 = now_9;
                  kind_1 = kind;
                }
              } else {
                now_10 = now_8;
                kind_1 = 4i;
              }
              real = tc_fmax(built, now_10);  // City.java:1061
              gx_13 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * v4386) - 0.5f));  // City.java:635
              gy_13 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * v7290) - 0.5f));  // City.java:636
              ix_17 = tc_f2i(gx_13);  // City.java:637
              iy_17 = tc_f2i(gy_13);  // City.java:638
              fx_21 = gx_13 - f32(ix_17);  // City.java:639
              fy_21 = gy_13 - f32(iy_17);  // City.java:640
              iy_off_9 = iy_17 * 6000i;  // City.java:641
              v795 = 1.0f - fx_21;  // City.java:642
              v796 = 1.0f - fy_21;  // City.java:644
              k_9 = 0i;
              white_1 = 0.0f;
              all = 0.0f;
              loop {
                if (k_9 >= 5i) {
                  break;
                } else {
                  is_23 = view[u32((v230 + k_9))];  // City.java:652
                  if ((tc_isnan(is_23) || tc_isnan(0.0f)) || (is_23 <= 0.0f)) {
                    white_2 = white_1;
                    all_1 = all;
                  } else {
                    if (k_9 != 4i) {
                      v4393 = 0i;
                    } else {
                      v4393 = 36000000i;
                    }
                    if (k_9 >= 3i) {
                      v4398 = 24i;
                    } else {
                      v4398 = 16i - (8i * k_9);
                    }
                    at_21 = (v4393 + iy_off_9) + ix_17;  // City.java:641
                    a_19 = (f32((photo[u32(at_21)] >> (u32(v4398) & 31u)) & 255i) * v795) + (f32((photo[u32((at_21 + 1i))] >> (u32(v4398) & 31u)) & 255i) * fx_21);  // City.java:642
                    b_19 = (f32((photo[u32((at_21 + 6000i))] >> (u32(v4398) & 31u)) & 255i) * v795) + (f32((photo[u32(((at_21 + 6000i) + 1i))] >> (u32(v4398) & 31u)) & 255i) * fx_21);  // City.java:643
                    v4432 = ((a_19 * v796) + (b_19 * fy_21)) / 255.0f;  // City.java:644
                    if (k_9 != 2i) {
                      if (k_9 <= 2i) {
                        v4438 = v4432;
                      } else {
                        v4438 = v4432 * v4432;
                      }
                    } else {
                      v4438 = (v4432 * v4432) * v4432;
                    }
                    white_2 = white_1 + (is_23 * v4438);  // City.java:655
                    all_1 = all + is_23;  // City.java:656
                  }
                  k_9 = k_9 + 1i;  // City.java:651
                  white_1 = white_2;
                  all = all_1;
                }
              }
              if ((tc_isnan(all) || tc_isnan(0.0f)) || (all <= 0.0f)) {
                v4443 = 1.0f;
              } else {
                v4443 = (white_1 + 1.0f) - all;
              }
              switch (0i) {
              default: {
                at_22 = (36000000i + iy_off_9) + ix_17;  // City.java:641
                a_20 = (f32((photo[u32(at_22)] >> 16u) & 255i) * v795) + (f32((photo[u32((at_22 + 1i))] >> 16u) & 255i) * fx_21);  // City.java:642
                b_20 = (f32((photo[u32((at_22 + 6000i))] >> 16u) & 255i) * v795) + (f32((photo[u32(((at_22 + 6000i) + 1i))] >> 16u) & 255i) * fx_21);  // City.java:643
                v4479 = ((a_20 * v796) + (b_20 * fy_21)) / 255.0f;  // City.java:644
                v4480 = v4479 * v4479;  // City.java:631
                a_21 = (f32((photo[u32(at_22)] >> 8u) & 255i) * v795) + (f32((photo[u32((at_22 + 1i))] >> 8u) & 255i) * fx_21);  // City.java:642
                b_21 = (f32((photo[u32((at_22 + 6000i))] >> 8u) & 255i) * v795) + (f32((photo[u32(((at_22 + 6000i) + 1i))] >> 8u) & 255i) * fx_21);  // City.java:643
                v4504 = ((a_21 * v796) + (b_21 * fy_21)) / 255.0f;  // City.java:644
                v4505 = v4504 * v4504;  // City.java:631
                a_22 = (f32(photo[u32(at_22)] & 255i) * v795) + (f32(photo[u32((at_22 + 1i))] & 255i) * fx_21);  // City.java:642
                b_22 = (f32(photo[u32((at_22 + 6000i))] & 255i) * v795) + (f32(photo[u32(((at_22 + 6000i) + 1i))] & 255i) * fx_21);  // City.java:643
                v4525 = ((a_22 * v796) + (b_22 * fy_21)) / 255.0f;  // City.java:644
                v4526 = v4525 * v4525;  // City.java:631
                v4527 = kind_1 != 0i;  // City.java:1066
                if (!v4527) {
                  if (!v7291) {
                    gx_14 = tc_fmax(0.0f, tc_fmin(2998.99f, (v4386 - 1.0f) - 0.5f));  // City.java:174
                    ix_18 = tc_f2i(gx_14);  // City.java:176
                    fx_22 = gx_14 - f32(ix_18);  // City.java:178
                    at_23 = v715 + ix_18;  // City.java:180
                    v803 = 1.0f - fx_22;  // City.java:181
                    gx_15 = tc_fmax(0.0f, tc_fmin(2998.99f, (v4386 + 1.0f) - 0.5f));  // City.java:174
                    ix_19 = tc_f2i(gx_15);  // City.java:176
                    fx_23 = gx_15 - f32(ix_19);  // City.java:178
                    at_24 = v715 + ix_19;  // City.java:180
                    v828 = 1.0f - fx_23;  // City.java:181
                    nx = (((((ground[u32(at_23)] * v803) + (ground[u32((at_23 + 1i))] * fx_22)) * v725) + (((ground[u32((at_23 + 3000i))] * v803) + (ground[u32(((at_23 + 3000i) + 1i))] * fx_22)) * fy_20)) - ((((ground[u32(at_24)] * v828) + (ground[u32((at_24 + 1i))] * fx_23)) * v725) + (((ground[u32((at_24 + 3000i))] * v828) + (ground[u32(((at_24 + 3000i) + 1i))] * fx_23)) * fy_20))) * 0.5f;  // City.java:1067
                    gy_14 = tc_fmax(0.0f, tc_fmin(2998.99f, (v7290 + 1.0f) - 0.5f));  // City.java:175
                    iy_18 = tc_f2i(gy_14);  // City.java:177
                    fy_22 = gy_14 - f32(iy_18);  // City.java:179
                    at_25 = (here_1 + (iy_18 * 3000i)) + ix_16;  // City.java:180
                    gy_15 = tc_fmax(0.0f, tc_fmin(2998.99f, (v7290 - 1.0f) - 0.5f));  // City.java:175
                    iy_19 = tc_f2i(gy_15);  // City.java:177
                    fy_23 = gy_15 - f32(iy_19);  // City.java:179
                    at_26 = (here_1 + (iy_19 * 3000i)) + ix_16;  // City.java:180
                    ny_1 = (((((ground[u32(at_25)] * v718) + (ground[u32((at_25 + 1i))] * fx_20)) * (1.0f - fy_22)) + (((ground[u32((at_25 + 3000i))] * v718) + (ground[u32(((at_25 + 3000i) + 1i))] * fx_20)) * fy_22)) - ((((ground[u32(at_26)] * v718) + (ground[u32((at_26 + 1i))] * fx_20)) * (1.0f - fy_23)) + (((ground[u32((at_26 + 3000i))] * v718) + (ground[u32(((at_26 + 3000i) + 1i))] * fx_20)) * fy_23))) * 0.5f;  // City.java:1068
                    one_3 = inverseSqrt((1.0f + (nx * nx)) + (ny_1 * ny_1));  // City.java:1069
                    nx_9 = nx * one_3;  // City.java:1070
                    ny_10 = ny_1 * one_3;  // City.java:1071
                    from_1 = 3920000i + (((4i * k0_2) * 640i) * 640i);  // City.java:1073
                    ax_6 = 2.0f * ((v4386 - 100.0f) - f32(k0_2 * 700i));  // City.java:1074
                    ay_6 = 2.0f * (v7290 - 100.0f);  // City.java:1075
                    v923 = (x_6 * 1.7f) + 9000.0f;  // City.java:1076
                    v925 = (y_6 * 1.7f) + 9000.0f;  // City.java:1076
                    bx_12 = floor(v923);  // City.java:67
                    by_12 = floor(v925);  // City.java:68
                    fx_24 = v923 - bx_12;  // City.java:69
                    fy_24 = v925 - by_12;  // City.java:70
                    fx_25 = (fx_24 * fx_24) * (3.0f - (2.0f * fx_24));  // City.java:71
                    fy_25 = (fy_24 * fy_24) * (3.0f - (2.0f * fy_24));  // City.java:72
                    ix_20 = tc_f2i(bx_12);  // City.java:73
                    iy_20 = tc_f2i(by_12);  // City.java:74
                    ix_off_4 = ix_20 * 374761393i;  // City.java:56
                    iy_off_10 = iy_20 * 668265263i;  // City.java:56
                    h_48 = ix_off_4 + iy_off_10;  // City.java:56
                    h_49 = (h_48 ^ bitcast<i32>(bitcast<u32>(h_48) >> 13u)) * 1274126177i;  // City.java:57
                    v946 = f32((h_49 ^ bitcast<i32>(bitcast<u32>(h_49) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                    v948 = (ix_20 + 1i) * 374761393i;  // City.java:56
                    h_50 = v948 + iy_off_10;  // City.java:56
                    h_51 = (h_50 ^ bitcast<i32>(bitcast<u32>(h_50) >> 13u)) * 1274126177i;  // City.java:57
                    v958 = v946 + (((f32((h_51 ^ bitcast<i32>(bitcast<u32>(h_51) >> 16u)) & 65535i) * 1.5258789e-5f) - v946) * fx_25);  // City.java:47
                    v960 = (iy_20 + 1i) * 668265263i;  // City.java:56
                    h_52 = ix_off_4 + v960;  // City.java:56
                    h_53 = (h_52 ^ bitcast<i32>(bitcast<u32>(h_52) >> 13u)) * 1274126177i;  // City.java:57
                    v967 = f32((h_53 ^ bitcast<i32>(bitcast<u32>(h_53) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                    h_54 = v948 + v960;  // City.java:56
                    h_55 = (h_54 ^ bitcast<i32>(bitcast<u32>(h_54) >> 13u)) * 1274126177i;  // City.java:57
                    grain = 0.88f + (0.24f * (v958 + (((v967 + (((f32((h_55 ^ bitcast<i32>(bitcast<u32>(h_55) >> 16u)) & 65535i) * 1.5258789e-5f) - v967) * fx_25)) - v958) * fy_25)));  // City.java:1076
                    gx_16 = tc_fmax(0.0f, tc_fmin(1278.99f, ax_6 - 0.5f));  // City.java:635
                    gy_16 = tc_fmax(0.0f, tc_fmin(1278.99f, ay_6 - 0.5f));  // City.java:636
                    ix_21 = tc_f2i(gx_16);  // City.java:637
                    iy_21 = tc_f2i(gy_16);  // City.java:638
                    fx_26 = gx_16 - f32(ix_21);  // City.java:639
                    fy_26 = gy_16 - f32(iy_21);  // City.java:640
                    at_27 = (from_1 + (iy_21 * 1280i)) + ix_21;  // City.java:641
                    v997 = 1.0f - fx_26;  // City.java:642
                    a_23 = (f32((farPhoto[u32(at_27)] >> 16u) & 255i) * v997) + (f32((farPhoto[u32((at_27 + 1i))] >> 16u) & 255i) * fx_26);  // City.java:642
                    b_23 = (f32((farPhoto[u32((at_27 + 1280i))] >> 16u) & 255i) * v997) + (f32((farPhoto[u32(((at_27 + 1280i) + 1i))] >> 16u) & 255i) * fx_26);  // City.java:643
                    v1020 = 1.0f - fy_26;  // City.java:644
                    v1024 = ((a_23 * v1020) + (b_23 * fy_26)) / 255.0f;  // City.java:644
                    r_12 = ((v1024 * v1024) * 1.1f) * grain;  // City.java:1077
                    a_24 = (f32((farPhoto[u32(at_27)] >> 8u) & 255i) * v997) + (f32((farPhoto[u32((at_27 + 1i))] >> 8u) & 255i) * fx_26);  // City.java:642
                    b_24 = (f32((farPhoto[u32((at_27 + 1280i))] >> 8u) & 255i) * v997) + (f32((farPhoto[u32(((at_27 + 1280i) + 1i))] >> 8u) & 255i) * fx_26);  // City.java:643
                    v1051 = ((a_24 * v1020) + (b_24 * fy_26)) / 255.0f;  // City.java:644
                    g_8 = ((v1051 * v1051) * 1.1f) * grain;  // City.java:1078
                    a_25 = (f32(farPhoto[u32(at_27)] & 255i) * v997) + (f32(farPhoto[u32((at_27 + 1i))] & 255i) * fx_26);  // City.java:642
                    b_25 = (f32(farPhoto[u32((at_27 + 1280i))] & 255i) * v997) + (f32(farPhoto[u32(((at_27 + 1280i) + 1i))] & 255i) * fx_26);  // City.java:643
                    v1073 = ((a_25 * v1020) + (b_25 * fy_26)) / 255.0f;  // City.java:644
                    b_46 = ((v1073 * v1073) * 1.1f) * grain;  // City.java:1079
                    nz_2 = one_3;
                    sunny_2 = 1.0f;
                    leanX_2 = 0.0f;
                    leanY_2 = 0.0f;
                    leanZ_2 = 0.0f;
                    wallish_1 = 0.0f;
                    open_4 = 1.0f;
                    mirror_3 = 0.0f;
                    shine_2 = shine;
                    break;
                  }
                }
                if (v4527) {
                  if (kind_1 != 4i) {
                    if (kind_1 < 10i) {
                      then = 0i;
                    } else {
                      then = 1i;
                    }
                    switch (0i) {
                    default: {
                      plan = kind_1 - 10i;  // City.java:1156
                      r0 = roof * 17i;  // City.java:1157
                      max_29 = tc_fmax(0.0f, tc_fmin(1.0f, (view[u32((t0 + 6i))] - (forms[u32((r0 + 13i))] * 10.5f)) / 90.0f));  // City.java:43
                      v2087 = (max_29 * max_29) * (3.0f - (2.0f * max_29));  // City.java:52
                      year_2 = view[u32((t0 + 5i))];  // City.java:93
                      step_4 = forms[u32((r0 + 14i))];  // City.java:94
                      came_2 = forms[u32((r0 + 15i))];  // City.java:95
                      v2092 = layer_3 != 0i;  // City.java:97
                      if (!v2092) {
                        if (!((tc_isnan(step_4) || tc_isnan(0.0f)) || (step_4 <= 0.0f))) {
                          v4531 = step_4 - tc_fmin(4.0f, step_4);  // City.java:98
                          max_30 = tc_fmax(0.0f, tc_fmin(1.0f, (year_2 - v4531) / (step_4 - v4531)));  // City.java:43
                          is_24 = (max_30 * max_30) * (3.0f - (2.0f * max_30));
                          break;
                        }
                      }
                      if (!v2092) {
                        if (!((tc_isnan(came_2) || tc_isnan(0.0f)) || (came_2 <= 0.0f))) {
                          v4542 = came_2 - 1.0f;  // City.java:100
                          max_31 = tc_fmax(0.0f, tc_fmin(1.0f, (year_2 - v4542) / (came_2 - v4542)));  // City.java:43
                          is_24 = v2087 * ((max_31 * max_31) * (3.0f - (2.0f * max_31)));  // City.java:100
                          break;
                        }
                      }
                      if (layer_3 != 1i) {
                        if (layer_3 != 2i) {
                          if (layer_3 != 8i) {
                            if (layer_3 <= 2i) {
                              is_24 = v2087;
                            } else {
                              is_24 = view[u32(((t0 + layer_3) - 3i))] * (1.0f - v2087);  // City.java:108
                            }
                          } else {
                            is_24 = view[u32((t0 + 8i))];  // City.java:106
                          }
                        } else {
                          is_24 = view[u32((t0 + 7i))];  // City.java:104
                        }
                      } else {
                        v4553 = came_2 - 1.0f;  // City.java:102
                        max_32 = tc_fmax(0.0f, tc_fmin(1.0f, (year_2 - v4553) / (came_2 - v4553)));  // City.java:43
                        is_24 = v2087 * (1.0f - ((max_32 * max_32) * (3.0f - (2.0f * max_32))));  // City.java:102
                      }
                    }
                    }
                    above_2 = z_6 - forms[u32((r0 + 12i))];  // City.java:1159
                    name = tc_f2i(forms[u32((r0 + 10i))]);  // City.java:1161
                    plot = f32(name & 63i) * 0.015625f;  // City.java:1162
                    look = name >> 6u;  // City.java:1163
                    v4582 = then == 0i;  // City.java:1164
                    if (v4582) {
                      skin = max(0i, tc_f2i(forms[u32((r0 + 9i))]) - 1i);
                    } else {
                      forms_val_4 = forms[u32((r0 + 8i))];  // City.java:1164
                      if ((tc_isnan(plot) || tc_isnan(0.5f)) || (plot <= 0.5f)) {
                        two = 0i;
                      } else {
                        two = 1i;
                      }
                      switch (0i) {
                      default: {
                        v4584 = plot * 7.7f;  // City.java:720
                        six = tc_f2i((v4584 - floor(v4584)) * 5.99f);  // City.java:720
                        is_25 = 6i + two;  // City.java:721
                        if (plan != 0i) {
                          if ((tc_isnan(forms_val_4) || tc_isnan(6.3f)) || (forms_val_4 >= 6.3f)) {
                            v4594 = (tc_isnan(forms_val_4) || tc_isnan(11.5f)) || (forms_val_4 <= 11.5f);  // City.java:726
                            if (!v4594) {
                              if (!(plan >= 3i)) {
                                is_28 = 12i + two;  // City.java:727
                                break;
                              }
                            }
                            if (!v4594) {
                              if (!(plan != 3i)) {
                                if (six >= 2i) {
                                  if (six >= 4i) {
                                    is_26 = 12i + six;
                                  } else {
                                    is_26 = six - 2i;
                                  }
                                } else {
                                  is_26 = 12i + six;
                                }
                                is_28 = is_26;
                                break;
                              }
                            }
                            if (v4594) {
                              is_28 = is_25;
                            } else {
                              if (six >= 2i) {
                                is_27 = 14i + six;
                              } else {
                                is_27 = six;
                              }
                              is_28 = is_27;
                            }
                          } else {
                            is_28 = 2i + two;  // City.java:725
                          }
                        } else {
                          is_28 = 20i + two;  // City.java:723
                        }
                      }
                      }
                      skin = is_28;
                    }
                    if (kind_1 != 5i) {
                      skin_2 = skin;
                    } else {
                      if ((tc_isnan(plot) || tc_isnan(0.5f)) || (plot <= 0.5f)) {
                        skin_1 = 1i;
                      } else {
                        skin_1 = 14i;
                      }
                      skin_2 = skin_1;
                    }
                    if (wall_6 < 0i) {
                      rx = v4386 - forms[u32((r0 + 3i))];  // City.java:1241
                      ry = v7290 - forms[u32((r0 + 4i))];  // City.java:1242
                      steep_8 = forms[u32((r0 + 5i))];  // City.java:290
                      if ((tc_isnan(steep_8) || tc_isnan(0.0f)) || (steep_8 != 0.0f)) {
                        if ((tc_isnan(steep_8) || tc_isnan(0.0f)) || (steep_8 <= 0.0f)) {
                          v5925 = 3i;
                        } else {
                          v5925 = 4i;
                        }
                      } else {
                        v5925 = 1i;
                      }
                      k_11 = 1i;
                      side_1 = 0i;
                      loop {
                        if (k_11 >= v5925) {
                          break;
                        } else {
                          steep_9 = forms[u32((r0 + 5i))];  // City.java:271
                          forms_val_9 = forms[u32(r0)];  // City.java:272
                          if ((tc_isnan(steep_9) || tc_isnan(0.0f)) || (steep_9 != 0.0f)) {
                            cos_5 = forms[u32((r0 + 6i))];  // City.java:276
                            sin_5 = forms[u32((r0 + 7i))];  // City.java:277
                            u_6 = (rx * cos_5) + (ry * sin_5);  // City.java:278
                            v_9 = (ry * cos_5) - (rx * sin_5);  // City.java:279
                            if ((tc_isnan(steep_9) || tc_isnan(0.0f)) || (steep_9 <= 0.0f)) {
                              if (k_11 != 2i) {
                                v5954 = -steep_9;  // City.java:283
                                forms_val_10 = forms[u32((r0 + 1i))];  // City.java:283
                                if (k_11 != 0i) {
                                  v5958 = -v_9;
                                } else {
                                  v5958 = v_9;
                                }
                                v5961 = v5954 * (forms_val_10 + v5958);
                              } else {
                                v5961 = forms[u32((r0 + 2i))];
                              }
                              h_146 = forms_val_9 + v5961;  // City.java:283
                            } else {
                              if (k_11 != 0i) {
                                if (k_11 != 1i) {
                                  if (k_11 != 2i) {
                                    v5950 = -v_9;
                                  } else {
                                    v5950 = v_9;
                                  }
                                } else {
                                  v5950 = -u_6;
                                }
                              } else {
                                v5950 = u_6;
                              }
                              h_146 = forms_val_9 - (steep_9 * v5950);  // City.java:281
                            }
                          } else {
                            h_146 = forms_val_9 + ((forms[u32((r0 + 1i))] * rx) + (forms[u32((r0 + 2i))] * ry));  // City.java:274
                          }
                          steep_10 = forms[u32((r0 + 5i))];  // City.java:271
                          forms_val_11 = forms[u32(r0)];  // City.java:272
                          if ((tc_isnan(steep_10) || tc_isnan(0.0f)) || (steep_10 != 0.0f)) {
                            cos_6 = forms[u32((r0 + 6i))];  // City.java:276
                            sin_6 = forms[u32((r0 + 7i))];  // City.java:277
                            u_7 = (rx * cos_6) + (ry * sin_6);  // City.java:278
                            v_10 = (ry * cos_6) - (rx * sin_6);  // City.java:279
                            if ((tc_isnan(steep_10) || tc_isnan(0.0f)) || (steep_10 <= 0.0f)) {
                              if (side_1 != 2i) {
                                v7406 = -steep_10;  // City.java:283
                                forms_val_12 = forms[u32((r0 + 1i))];  // City.java:283
                                if (side_1 != 0i) {
                                  v7410 = -v_10;
                                } else {
                                  v7410 = v_10;
                                }
                                v7413 = v7406 * (forms_val_12 + v7410);
                              } else {
                                v7413 = forms[u32((r0 + 2i))];
                              }
                              h_147 = forms_val_11 + v7413;  // City.java:283
                            } else {
                              if (side_1 != 0i) {
                                if (side_1 != 1i) {
                                  if (side_1 != 2i) {
                                    v7402 = -v_10;
                                  } else {
                                    v7402 = v_10;
                                  }
                                } else {
                                  v7402 = -u_7;
                                }
                              } else {
                                v7402 = u_7;
                              }
                              h_147 = forms_val_11 - (steep_10 * v7402);  // City.java:281
                            }
                          } else {
                            h_147 = forms_val_11 + ((forms[u32((r0 + 1i))] * rx) + (forms[u32((r0 + 2i))] * ry));  // City.java:274
                          }
                          if ((tc_isnan(h_146) || tc_isnan(h_147)) || (h_146 >= h_147)) {
                            side_2 = side_1;
                          } else {
                            side_2 = k_11;
                          }
                          k_11 = k_11 + 1i;  // City.java:1245
                          side_1 = side_2;
                        }
                      }
                      v2623 = -is_24;  // City.java:1248
                      steep_11 = forms[u32((r0 + 5i))];  // City.java:271
                      h_148 = forms[u32(r0)] * 0.0f;  // City.java:272
                      if ((tc_isnan(steep_11) || tc_isnan(0.0f)) || (steep_11 != 0.0f)) {
                        cos_7 = forms[u32((r0 + 6i))];  // City.java:276
                        sin_7 = forms[u32((r0 + 7i))];  // City.java:277
                        u_8 = cos_7 + (0.0f * sin_7);  // City.java:278
                        v_11 = (0.0f * cos_7) - sin_7;  // City.java:279
                        if ((tc_isnan(steep_11) || tc_isnan(0.0f)) || (steep_11 <= 0.0f)) {
                          if (side_1 != 2i) {
                            v5981 = -steep_11;  // City.java:283
                            v5983 = forms[u32((r0 + 1i))] * 0.0f;  // City.java:283
                            if (side_1 != 0i) {
                              v5986 = -v_11;
                            } else {
                              v5986 = v_11;
                            }
                            v5989 = v5981 * (v5983 + v5986);
                          } else {
                            v5989 = forms[u32((r0 + 2i))] * 0.0f;
                          }
                          h_149 = h_148 + v5989;  // City.java:283
                        } else {
                          if (side_1 != 0i) {
                            if (side_1 != 1i) {
                              if (side_1 != 2i) {
                                v5976 = -v_11;
                              } else {
                                v5976 = v_11;
                              }
                            } else {
                              v5976 = -u_8;
                            }
                          } else {
                            v5976 = u_8;
                          }
                          h_149 = h_148 - (steep_11 * v5976);  // City.java:281
                        }
                      } else {
                        h_149 = h_148 + (forms[u32((r0 + 1i))] + (forms[u32((r0 + 2i))] * 0.0f));  // City.java:274
                      }
                      nx_6 = v2623 * h_149;  // City.java:1248
                      steep_12 = forms[u32((r0 + 5i))];  // City.java:271
                      h_150 = forms[u32(r0)] * 0.0f;  // City.java:272
                      if ((tc_isnan(steep_12) || tc_isnan(0.0f)) || (steep_12 != 0.0f)) {
                        cos_8 = forms[u32((r0 + 6i))];  // City.java:276
                        sin_8 = forms[u32((r0 + 7i))];  // City.java:277
                        u_9 = (0.0f * cos_8) + sin_8;  // City.java:278
                        v_12 = cos_8 - (0.0f * sin_8);  // City.java:279
                        if ((tc_isnan(steep_12) || tc_isnan(0.0f)) || (steep_12 <= 0.0f)) {
                          if (side_1 != 2i) {
                            v7432 = -steep_12;  // City.java:283
                            v7434 = forms[u32((r0 + 1i))] * 0.0f;  // City.java:283
                            if (side_1 != 0i) {
                              v7437 = -v_12;
                            } else {
                              v7437 = v_12;
                            }
                            v7440 = v7432 * (v7434 + v7437);
                          } else {
                            v7440 = forms[u32((r0 + 2i))] * 0.0f;
                          }
                          h_151 = h_150 + v7440;  // City.java:283
                        } else {
                          if (side_1 != 0i) {
                            if (side_1 != 1i) {
                              if (side_1 != 2i) {
                                v7427 = -v_12;
                              } else {
                                v7427 = v_12;
                              }
                            } else {
                              v7427 = -u_9;
                            }
                          } else {
                            v7427 = u_9;
                          }
                          h_151 = h_150 - (steep_12 * v7427);  // City.java:281
                        }
                      } else {
                        h_151 = h_150 + ((forms[u32((r0 + 1i))] * 0.0f) + forms[u32((r0 + 2i))]);  // City.java:274
                      }
                      switch (0i) {
                      default: {
                        ny_7 = is_24 * h_151;  // City.java:1249
                        one_7 = inverseSqrt((1.0f + (nx_6 * nx_6)) + (ny_7 * ny_7));  // City.java:1250
                        nx_7 = nx_6 * one_7;  // City.java:1251
                        ny_8 = ny_7 * one_7;  // City.java:1252
                        tone_4 = 0.75f + (0.5f * plot);  // City.java:1254
                        if (v4582) {
                          if (!(look == 3i)) {
                            if (!(look == 4i)) {
                              if (look != 7i) {
                                slate = 0.12f;
                                break;
                              }
                            }
                          }
                          slate = 0.22f;
                        } else {
                          slate = 0.115f;
                        }
                      }
                      }
                      if ((tc_isnan(one_7) || tc_isnan(0.96f)) || (one_7 <= 0.96f)) {
                        row_3 = z_6 / 0.16f;  // City.java:1261
                        max_46 = tc_fmax(0.0f, tc_fmin(1.0f, (pixel - 0.03f) / 0.089999996f));  // City.java:43
                        close = 1.0f - ((max_46 * max_46) * (3.0f - (2.0f * max_46)));  // City.java:1262
                        floor_9 = floor(row_3);  // City.java:1263
                        v2808 = floor_9 * 0.5f;  // City.java:1263
                        one2 = tc_f2i((((((x_6 * ny_8) - (y_6 * nx_7)) / sqrt(((nx_7 * nx_7) + (ny_8 * ny_8)) + 1.0e-4f)) / 0.3f) + 9000.0f) + (0.5f * (v2808 - floor(v2808))));  // City.java:1263
                        h_172 = (one2 * 374761393i) + ((tc_f2i(row_3) + 500i) * 668265263i);  // City.java:56
                        h_173 = (h_172 ^ bitcast<i32>(bitcast<u32>(h_172) >> 13u)) * 1274126177i;  // City.java:57
                        max_47 = tc_fmax(0.0f, tc_fmin(1.0f, ((row_3 - floor_9) - 0.05f) / 0.2f));  // City.java:43
                        tone_6 = tone_4 * (1.0f + (close * ((0.5f * ((f32((h_173 ^ bitcast<i32>(bitcast<u32>(h_173) >> 16u)) & 65535i) * 1.5258789e-5f) - 0.5f)) - (0.35f * (1.0f - ((max_47 * max_47) * (3.0f - (2.0f * max_47))))))));  // City.java:1264
                        v2850 = (x_6 * 0.4f) + 3000.0f;  // City.java:1265
                        v2852 = (y_6 * 0.4f) + 3000.0f;  // City.java:1265
                        bx_26 = floor(v2850);  // City.java:67
                        by_26 = floor(v2852);  // City.java:68
                        fx_64 = v2850 - bx_26;  // City.java:69
                        fy_64 = v2852 - by_26;  // City.java:70
                        fx_65 = (fx_64 * fx_64) * (3.0f - (2.0f * fx_64));  // City.java:71
                        fy_65 = (fy_64 * fy_64) * (3.0f - (2.0f * fy_64));  // City.java:72
                        ix_48 = tc_f2i(bx_26);  // City.java:73
                        iy_48 = tc_f2i(by_26);  // City.java:74
                        ix_off_16 = ix_48 * 374761393i;  // City.java:56
                        iy_off_22 = iy_48 * 668265263i;  // City.java:56
                        h_174 = ix_off_16 + iy_off_22;  // City.java:56
                        h_175 = (h_174 ^ bitcast<i32>(bitcast<u32>(h_174) >> 13u)) * 1274126177i;  // City.java:57
                        v2867 = f32((h_175 ^ bitcast<i32>(bitcast<u32>(h_175) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                        v2869 = (ix_48 + 1i) * 374761393i;  // City.java:56
                        h_176 = v2869 + iy_off_22;  // City.java:56
                        h_177 = (h_176 ^ bitcast<i32>(bitcast<u32>(h_176) >> 13u)) * 1274126177i;  // City.java:57
                        v2879 = v2867 + (((f32((h_177 ^ bitcast<i32>(bitcast<u32>(h_177) >> 16u)) & 65535i) * 1.5258789e-5f) - v2867) * fx_65);  // City.java:47
                        v2881 = (iy_48 + 1i) * 668265263i;  // City.java:56
                        h_178 = ix_off_16 + v2881;  // City.java:56
                        h_179 = (h_178 ^ bitcast<i32>(bitcast<u32>(h_178) >> 13u)) * 1274126177i;  // City.java:57
                        v2888 = f32((h_179 ^ bitcast<i32>(bitcast<u32>(h_179) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                        h_180 = v2869 + v2881;  // City.java:56
                        h_181 = (h_180 ^ bitcast<i32>(bitcast<u32>(h_180) >> 13u)) * 1274126177i;  // City.java:57
                        tone_7 = tone_6 * (0.85f + (0.3f * (v2879 + (((v2888 + (((f32((h_181 ^ bitcast<i32>(bitcast<u32>(h_181) >> 16u)) & 65535i) * 1.5258789e-5f) - v2888) * fx_65)) - v2879) * fy_65))));  // City.java:1265
                      } else {
                        v2636 = (x_6 * 0.6f) + 3000.0f;  // City.java:1257
                        v2638 = (y_6 * 0.6f) + 3000.0f;  // City.java:1257
                        bx_23 = floor(v2636);  // City.java:67
                        by_23 = floor(v2638);  // City.java:68
                        fx_60 = v2636 - bx_23;  // City.java:69
                        fy_60 = v2638 - by_23;  // City.java:70
                        fx_61 = (fx_60 * fx_60) * (3.0f - (2.0f * fx_60));  // City.java:71
                        fy_61 = (fy_60 * fy_60) * (3.0f - (2.0f * fy_60));  // City.java:72
                        ix_46 = tc_f2i(bx_23);  // City.java:73
                        iy_46 = tc_f2i(by_23);  // City.java:74
                        ix_off_14 = ix_46 * 374761393i;  // City.java:56
                        iy_off_20 = iy_46 * 668265263i;  // City.java:56
                        h_152 = ix_off_14 + iy_off_20;  // City.java:56
                        h_153 = (h_152 ^ bitcast<i32>(bitcast<u32>(h_152) >> 13u)) * 1274126177i;  // City.java:57
                        v2658 = f32((h_153 ^ bitcast<i32>(bitcast<u32>(h_153) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                        v2660 = (ix_46 + 1i) * 374761393i;  // City.java:56
                        h_154 = v2660 + iy_off_20;  // City.java:56
                        h_155 = (h_154 ^ bitcast<i32>(bitcast<u32>(h_154) >> 13u)) * 1274126177i;  // City.java:57
                        v2670 = v2658 + (((f32((h_155 ^ bitcast<i32>(bitcast<u32>(h_155) >> 16u)) & 65535i) * 1.5258789e-5f) - v2658) * fx_61);  // City.java:47
                        v2672 = (iy_46 + 1i) * 668265263i;  // City.java:56
                        h_156 = ix_off_14 + v2672;  // City.java:56
                        h_157 = (h_156 ^ bitcast<i32>(bitcast<u32>(h_156) >> 13u)) * 1274126177i;  // City.java:57
                        v2679 = f32((h_157 ^ bitcast<i32>(bitcast<u32>(h_157) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                        h_158 = v2660 + v2672;  // City.java:56
                        h_159 = (h_158 ^ bitcast<i32>(bitcast<u32>(h_158) >> 13u)) * 1274126177i;  // City.java:57
                        max_43 = tc_fmax(0.0f, tc_fmin(1.0f, (pixel - 0.03f) / 0.120000005f));  // City.java:43
                        v2710 = (x_6 * 9.0f) + 3000.0f;  // City.java:1257
                        v2712 = (y_6 * 9.0f) + 3000.0f;  // City.java:1257
                        bx_24 = floor(v2710);  // City.java:67
                        by_24 = floor(v2712);  // City.java:68
                        fx_62 = v2710 - bx_24;  // City.java:69
                        fy_62 = v2712 - by_24;  // City.java:70
                        fx_63 = (fx_62 * fx_62) * (3.0f - (2.0f * fx_62));  // City.java:71
                        fy_63 = (fy_62 * fy_62) * (3.0f - (2.0f * fy_62));  // City.java:72
                        ix_47 = tc_f2i(bx_24);  // City.java:73
                        iy_47 = tc_f2i(by_24);  // City.java:74
                        ix_off_15 = ix_47 * 374761393i;  // City.java:56
                        iy_off_21 = iy_47 * 668265263i;  // City.java:56
                        h_160 = ix_off_15 + iy_off_21;  // City.java:56
                        h_161 = (h_160 ^ bitcast<i32>(bitcast<u32>(h_160) >> 13u)) * 1274126177i;  // City.java:57
                        v2727 = f32((h_161 ^ bitcast<i32>(bitcast<u32>(h_161) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                        v2729 = (ix_47 + 1i) * 374761393i;  // City.java:56
                        h_162 = v2729 + iy_off_21;  // City.java:56
                        h_163 = (h_162 ^ bitcast<i32>(bitcast<u32>(h_162) >> 13u)) * 1274126177i;  // City.java:57
                        v2739 = v2727 + (((f32((h_163 ^ bitcast<i32>(bitcast<u32>(h_163) >> 16u)) & 65535i) * 1.5258789e-5f) - v2727) * fx_63);  // City.java:47
                        v2741 = (iy_47 + 1i) * 668265263i;  // City.java:56
                        h_164 = ix_off_15 + v2741;  // City.java:56
                        h_165 = (h_164 ^ bitcast<i32>(bitcast<u32>(h_164) >> 13u)) * 1274126177i;  // City.java:57
                        v2748 = f32((h_165 ^ bitcast<i32>(bitcast<u32>(h_165) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                        h_166 = v2729 + v2741;  // City.java:56
                        h_167 = (h_166 ^ bitcast<i32>(bitcast<u32>(h_166) >> 13u)) * 1274126177i;  // City.java:57
                        tone_5 = tone_4 * ((0.8f + (0.4f * (v2670 + (((v2679 + (((f32((h_159 ^ bitcast<i32>(bitcast<u32>(h_159) >> 16u)) & 65535i) * 1.5258789e-5f) - v2679) * fx_61)) - v2670) * fy_61)))) + ((0.25f * (1.0f - ((max_43 * max_43) * (3.0f - (2.0f * max_43))))) * ((v2739 + (((v2748 + (((f32((h_167 ^ bitcast<i32>(bitcast<u32>(h_167) >> 16u)) & 65535i) * 1.5258789e-5f) - v2748) * fx_63)) - v2739) * fy_63)) - 0.5f)));  // City.java:1257
                        if (v4582) {
                          cell_2 = (max(0i, min(2999i, tc_f2i(v7290))) * 3000i) + max(0i, min(2999i, tc_f2i(v4386)));  // City.java:394
                          what_4 = shapes[u32(((4i + (layer_3 * 9000000i)) + cell_2))];  // City.java:395
                          if (what_4 >= 0i) {
                            d_7 = 0.5f;
                          } else {
                            at_47 = (shapes[0u] - what_4) - 1i;  // City.java:398
                            many_6 = shapes[u32((at_47 + 1i))];  // City.java:399
                            steep_13 = forms[u32((r0 + 5i))];  // City.java:290
                            if ((tc_isnan(steep_13) || tc_isnan(0.0f)) || (steep_13 != 0.0f)) {
                              if ((tc_isnan(steep_13) || tc_isnan(0.0f)) || (steep_13 <= 0.0f)) {
                                v8220 = 3i;
                              } else {
                                v8220 = 4i;
                              }
                            } else {
                              v8220 = 1i;
                            }
                            k_12 = 0i;
                            h_168 = 1.0e9f;
                            loop {
                              if (k_12 >= v8220) {
                                break;
                              } else {
                                v7449 = v4386 - forms[u32((r0 + 3i))];  // City.java:300
                                v7451 = v7290 - forms[u32((r0 + 4i))];  // City.java:300
                                steep_14 = forms[u32((r0 + 5i))];  // City.java:271
                                forms_val_13 = forms[u32(r0)];  // City.java:272
                                if ((tc_isnan(steep_14) || tc_isnan(0.0f)) || (steep_14 != 0.0f)) {
                                  cos_9 = forms[u32((r0 + 6i))];  // City.java:276
                                  sin_9 = forms[u32((r0 + 7i))];  // City.java:277
                                  u_10 = (v7449 * cos_9) + (v7451 * sin_9);  // City.java:278
                                  v_13 = (v7451 * cos_9) - (v7449 * sin_9);  // City.java:279
                                  if ((tc_isnan(steep_14) || tc_isnan(0.0f)) || (steep_14 <= 0.0f)) {
                                    if (k_12 != 2i) {
                                      v8240 = -steep_14;  // City.java:283
                                      forms_val_14 = forms[u32((r0 + 1i))];  // City.java:283
                                      if (k_12 != 0i) {
                                        v8244 = -v_13;
                                      } else {
                                        v8244 = v_13;
                                      }
                                      v8247 = v8240 * (forms_val_14 + v8244);
                                    } else {
                                      v8247 = forms[u32((r0 + 2i))];
                                    }
                                    h_169 = forms_val_13 + v8247;  // City.java:283
                                  } else {
                                    if (k_12 != 0i) {
                                      if (k_12 != 1i) {
                                        if (k_12 != 2i) {
                                          v8236 = -v_13;
                                        } else {
                                          v8236 = v_13;
                                        }
                                      } else {
                                        v8236 = -u_10;
                                      }
                                    } else {
                                      v8236 = u_10;
                                    }
                                    h_169 = forms_val_13 - (steep_14 * v8236);  // City.java:281
                                  }
                                } else {
                                  h_169 = forms_val_13 + ((forms[u32((r0 + 1i))] * v7449) + (forms[u32((r0 + 2i))] * v7451));  // City.java:274
                                }
                                h_168 = tc_fmin(h_168, h_169);  // City.java:300
                                k_12 = k_12 + 1i;  // City.java:299
                              }
                            }
                            v7454 = at_47 + 2i;  // City.java:402
                            v7455 = h_168 - 1.0f;  // City.java:405
                            i_12 = 0i;
                            d_5 = 0.5f;
                            loop {
                              if (i_12 >= many_6) {
                                d_7 = d_5;
                                break;
                              } else {
                                one_8 = shapes[u32((v7454 + i_12))];  // City.java:402
                                pair_2 = shapes[1u] + (2i * one_8);  // City.java:403
                                if (shapes[u32(pair_2)] != roof) {
                                  if (shapes[u32((pair_2 + 1i))] != roof) {
                                    other = -1i;
                                  } else {
                                    other = shapes[u32(pair_2)];
                                  }
                                } else {
                                  other = shapes[u32((pair_2 + 1i))];
                                }
                                switch (0i) {
                                default: {
                                  if (other < 0i) {
                                    d_6 = d_5;
                                  } else {
                                    if (!(other == 0i)) {
                                      r_10 = other * 17i;  // City.java:296
                                      steep_15 = forms[u32((r_10 + 5i))];  // City.java:290
                                      if ((tc_isnan(steep_15) || tc_isnan(0.0f)) || (steep_15 != 0.0f)) {
                                        if ((tc_isnan(steep_15) || tc_isnan(0.0f)) || (steep_15 <= 0.0f)) {
                                          v8249 = 3i;
                                        } else {
                                          v8249 = 4i;
                                        }
                                      } else {
                                        v8249 = 1i;
                                      }
                                      k_13 = 0i;
                                      h_170 = 1.0e9f;
                                      loop {
                                        if (k_13 >= v8249) {
                                          break;
                                        } else {
                                          v7458 = v4386 - forms[u32((r_10 + 3i))];  // City.java:300
                                          v7460 = v7290 - forms[u32((r_10 + 4i))];  // City.java:300
                                          steep_16 = forms[u32((r_10 + 5i))];  // City.java:271
                                          forms_val_15 = forms[u32(r_10)];  // City.java:272
                                          if ((tc_isnan(steep_16) || tc_isnan(0.0f)) || (steep_16 != 0.0f)) {
                                            cos_10 = forms[u32((r_10 + 6i))];  // City.java:276
                                            sin_10 = forms[u32((r_10 + 7i))];  // City.java:277
                                            u_11 = (v7458 * cos_10) + (v7460 * sin_10);  // City.java:278
                                            v_14 = (v7460 * cos_10) - (v7458 * sin_10);  // City.java:279
                                            if ((tc_isnan(steep_16) || tc_isnan(0.0f)) || (steep_16 <= 0.0f)) {
                                              if (k_13 != 2i) {
                                                v8282 = -steep_16;  // City.java:283
                                                forms_val_16 = forms[u32((r_10 + 1i))];  // City.java:283
                                                if (k_13 != 0i) {
                                                  v8286 = -v_14;
                                                } else {
                                                  v8286 = v_14;
                                                }
                                                v8289 = v8282 * (forms_val_16 + v8286);
                                              } else {
                                                v8289 = forms[u32((r_10 + 2i))];
                                              }
                                              h_171 = forms_val_15 + v8289;  // City.java:283
                                            } else {
                                              if (k_13 != 0i) {
                                                if (k_13 != 1i) {
                                                  if (k_13 != 2i) {
                                                    v8278 = -v_14;
                                                  } else {
                                                    v8278 = v_14;
                                                  }
                                                } else {
                                                  v8278 = -u_11;
                                                }
                                              } else {
                                                v8278 = u_11;
                                              }
                                              h_171 = forms_val_15 - (steep_16 * v8278);  // City.java:281
                                            }
                                          } else {
                                            h_171 = forms_val_15 + ((forms[u32((r_10 + 1i))] * v7458) + (forms[u32((r_10 + 2i))] * v7460));  // City.java:274
                                          }
                                          h_170 = tc_fmin(h_170, h_171);  // City.java:300
                                          k_13 = k_13 + 1i;  // City.java:299
                                        }
                                      }
                                      if ((tc_isnan(h_170) || tc_isnan(v7455)) || (h_170 >= v7455)) {
                                        d_6 = d_5;
                                        break;
                                      }
                                    }
                                    w_7 = shapes[2u] + (one_8 * 7i);  // City.java:406
                                    ax_8 = v4386 - forms[u32(w_7)];  // City.java:407
                                    ay_8 = v7290 - forms[u32((w_7 + 1i))];  // City.java:408
                                    bx_25 = forms[u32((w_7 + 2i))] - forms[u32(w_7)];  // City.java:409
                                    by_25 = forms[u32((w_7 + 3i))] - forms[u32((w_7 + 1i))];  // City.java:410
                                    max_44 = tc_fmax(0.0f, tc_fmin(1.0f, ((ax_8 * bx_25) + (ay_8 * by_25)) / ((bx_25 * bx_25) + (by_25 * by_25))));  // City.java:43
                                    v6043 = ax_8 - (max_44 * bx_25);  // City.java:412
                                    v6046 = ay_8 - (max_44 * by_25);  // City.java:412
                                    d_6 = tc_fmin(d_5, sqrt((v6043 * v6043) + (v6046 * v6046)));  // City.java:412
                                  }
                                }
                                }
                                i_12 = i_12 + 1i;  // City.java:401
                                d_5 = d_6;
                              }
                            }
                          }
                          max_45 = tc_fmax(0.0f, tc_fmin(1.0f, (pixel - 0.25f) / 0.55f));  // City.java:43
                          stone_1 = tc_fmax(0.0f, tc_fmin(1.0f, ((0.25f - d_7) / tc_fmax(0.02f, pixel)) + 0.5f)) * (1.0f - ((max_45 * max_45) * (3.0f - (2.0f * max_45))));
                        } else {
                          stone_1 = 0.0f;
                        }
                        tone_7 = tone_5 + (((0.26f / slate) - tone_5) * stone_1);
                      }
                      lr_2 = slate * tone_7;  // City.java:1267
                      lg_2 = lr_2 * 0.98f;  // City.java:1268
                      if (v4582) {
                        v2906 = 0.98f;
                      } else {
                        v2906 = 1.08f;
                      }
                      lb_2 = lr_2 * v2906;  // City.java:1269
                      wallish = 0.0f;
                      lr_3 = lr_2;
                      lg_3 = lg_2;
                      nx_8 = nx_7;
                      ny_9 = ny_8;
                      nz_1 = one_7;
                      sunny_1 = 1.0f;
                      leanX_1 = 0.0f;
                      leanY_1 = 0.0f;
                      leanZ_1 = 0.0f;
                      open_3 = 1.0f;
                      mirror_2 = 0.0f;
                      shine_1 = 0.0f;
                    } else {
                      w_4 = shapes[2u] + (wall_6 * 7i);  // City.java:1172
                      ax_7 = forms[u32(w_4)];  // City.java:1173
                      ay_7 = forms[u32((w_4 + 1i))];  // City.java:1174
                      bx_20 = forms[u32((w_4 + 2i))] - ax_7;  // City.java:1175
                      by_20 = forms[u32((w_4 + 3i))] - ay_7;  // City.java:1176
                      size = (bx_20 * bx_20) + (by_20 * by_20);  // City.java:1177
                      one_5 = inverseSqrt(size);  // City.java:1178
                      nx_4 = (-by_20) * one_5;  // City.java:1179
                      ny_5 = (-bx_20) * one_5;  // City.java:1180
                      if ((tc_isnan(((nx_4 * dx_2) + (ny_5 * dy_2))) || tc_isnan(0.0f)) || (((nx_4 * dx_2) + (ny_5 * dy_2)) <= 0.0f)) {
                        ny_6 = ny_5;
                        nx_5 = nx_4;
                      } else {
                        nx_5 = -nx_4;  // City.java:1183
                        ny_6 = -ny_5;  // City.java:1184
                      }
                      run = forms[u32((w_4 + 6i))];  // City.java:1187
                      forms_val_5 = forms[u32((w_4 + 4i))];  // City.java:1188
                      v2143 = forms_val_5 + ((forms[u32((w_4 + 5i))] - forms_val_5) * tc_fmax(0.0f, tc_fmin(1.0f, (((v4386 - ax_7) * bx_20) + ((v7290 - ay_7) * by_20)) / size)));  // City.java:47
                      v2144 = -ny_6;  // City.java:1189
                      if ((tc_isnan((((bx_20 * v2144) - (by_20 * nx_5)) * (forms[u32((w_4 + 5i))] - forms[u32((w_4 + 4i))]))) || tc_isnan(0.0f)) || ((((bx_20 * v2144) - (by_20 * nx_5)) * (forms[u32((w_4 + 5i))] - forms[u32((w_4 + 4i))])) >= 0.0f)) {
                        u_4 = v2143;
                      } else {
                        u_4 = run - v2143;  // City.java:1190
                      }
                      switch (0i) {
                      default: {
                        v_4 = tc_fmax(0.0f, above_2) / tc_fmax(0.05f, is_24);  // City.java:1192
                        eaves = forms[u32((r0 + 8i))];  // City.java:1193
                        facing = abs((dx_2 * nx_5) + (dy_2 * ny_6));  // City.java:1194
                        v2161 = before_6 <= 0i;  // City.java:1195
                        if (!v2161) {
                          switch (0i) {
                          default: {
                            r_6 = before_6 * 17i;  // City.java:91
                            max_33 = tc_fmax(0.0f, tc_fmin(1.0f, (view[u32((t0 + 6i))] - (forms[u32((r_6 + 13i))] * 10.5f)) / 90.0f));  // City.java:43
                            v2174 = (max_33 * max_33) * (3.0f - (2.0f * max_33));  // City.java:52
                            year_3 = view[u32((t0 + 5i))];  // City.java:93
                            step_5 = forms[u32((r_6 + 14i))];  // City.java:94
                            came_3 = forms[u32((r_6 + 15i))];  // City.java:95
                            if (!v2092) {
                              if (!((tc_isnan(step_5) || tc_isnan(0.0f)) || (step_5 <= 0.0f))) {
                                v4607 = step_5 - tc_fmin(4.0f, step_5);  // City.java:98
                                max_34 = tc_fmax(0.0f, tc_fmin(1.0f, (year_3 - v4607) / (step_5 - v4607)));  // City.java:43
                                is_29 = (max_34 * max_34) * (3.0f - (2.0f * max_34));
                                break;
                              }
                            }
                            if (!v2092) {
                              if (!((tc_isnan(came_3) || tc_isnan(0.0f)) || (came_3 <= 0.0f))) {
                                v4618 = came_3 - 1.0f;  // City.java:100
                                max_35 = tc_fmax(0.0f, tc_fmin(1.0f, (year_3 - v4618) / (came_3 - v4618)));  // City.java:43
                                is_29 = v2174 * ((max_35 * max_35) * (3.0f - (2.0f * max_35)));  // City.java:100
                                break;
                              }
                            }
                            if (layer_3 != 1i) {
                              if (layer_3 != 2i) {
                                if (layer_3 != 8i) {
                                  if (layer_3 <= 2i) {
                                    is_29 = v2174;
                                  } else {
                                    is_29 = view[u32(((t0 + layer_3) - 3i))] * (1.0f - v2174);  // City.java:108
                                  }
                                } else {
                                  is_29 = view[u32((t0 + 8i))];  // City.java:106
                                }
                              } else {
                                is_29 = view[u32((t0 + 7i))];  // City.java:104
                              }
                            } else {
                              v4629 = came_3 - 1.0f;  // City.java:102
                              max_36 = tc_fmax(0.0f, tc_fmin(1.0f, (year_3 - v4629) / (came_3 - v4629)));  // City.java:43
                              is_29 = v2174 * (1.0f - ((max_36 * max_36) * (3.0f - (2.0f * max_36))));  // City.java:102
                            }
                          }
                          }
                          if (!((tc_isnan(is_29) || tc_isnan(0.5f)) || (is_29 <= 0.5f))) {
                            steep_6 = forms[u32((r_6 + 5i))];  // City.java:290
                            if ((tc_isnan(steep_6) || tc_isnan(0.0f)) || (steep_6 != 0.0f)) {
                              if ((tc_isnan(steep_6) || tc_isnan(0.0f)) || (steep_6 <= 0.0f)) {
                                v7307 = 3i;
                              } else {
                                v7307 = 4i;
                              }
                            } else {
                              v7307 = 1i;
                            }
                            k_10 = 0i;
                            h_122 = 1.0e9f;
                            loop {
                              if (k_10 >= v7307) {
                                break;
                              } else {
                                v4651 = v4386 - forms[u32((r_6 + 3i))];  // City.java:300
                                v4653 = v7290 - forms[u32((r_6 + 4i))];  // City.java:300
                                steep_7 = forms[u32((r_6 + 5i))];  // City.java:271
                                forms_val_6 = forms[u32(r_6)];  // City.java:272
                                if ((tc_isnan(steep_7) || tc_isnan(0.0f)) || (steep_7 != 0.0f)) {
                                  cos_4 = forms[u32((r_6 + 6i))];  // City.java:276
                                  sin_4 = forms[u32((r_6 + 7i))];  // City.java:277
                                  u_5 = (v4651 * cos_4) + (v4653 * sin_4);  // City.java:278
                                  v_5 = (v4653 * cos_4) - (v4651 * sin_4);  // City.java:279
                                  if ((tc_isnan(steep_7) || tc_isnan(0.0f)) || (steep_7 <= 0.0f)) {
                                    if (k_10 != 2i) {
                                      v7340 = -steep_7;  // City.java:283
                                      forms_val_7 = forms[u32((r_6 + 1i))];  // City.java:283
                                      if (k_10 != 0i) {
                                        v7344 = -v_5;
                                      } else {
                                        v7344 = v_5;
                                      }
                                      v7347 = v7340 * (forms_val_7 + v7344);
                                    } else {
                                      v7347 = forms[u32((r_6 + 2i))];
                                    }
                                    h_123 = forms_val_6 + v7347;  // City.java:283
                                  } else {
                                    if (k_10 != 0i) {
                                      if (k_10 != 1i) {
                                        if (k_10 != 2i) {
                                          v7336 = -v_5;
                                        } else {
                                          v7336 = v_5;
                                        }
                                      } else {
                                        v7336 = -u_5;
                                      }
                                    } else {
                                      v7336 = u_5;
                                    }
                                    h_123 = forms_val_6 - (steep_7 * v7336);  // City.java:281
                                  }
                                } else {
                                  h_123 = forms_val_6 + ((forms[u32((r_6 + 1i))] * v4651) + (forms[u32((r_6 + 2i))] * v4653));  // City.java:274
                                }
                                h_122 = tc_fmin(h_122, h_123);  // City.java:300
                                k_10 = k_10 + 1i;  // City.java:299
                              }
                            }
                            step_6 = ((eaves - h_122) + forms[u32((r0 + 12i))]) - forms[u32((r_6 + 12i))];
                            break;
                          }
                        }
                        step_6 = 1.0e9f;
                      }
                      }
                      switch (0i) {
                      default: {
                        bay = (f32(walls[u32((skin_2 * 16i))]) / 1000.0f) / f32(walls[u32(((skin_2 * 16i) + 5i))]);  // City.java:1196
                        if (!v4582) {
                          if (!((tc_isnan(step_6) || tc_isnan(1.0e9f)) || (step_6 >= 1.0e9f))) {
                            blank = 1i;
                            break;
                          }
                        }
                        blank = 0i;
                      }
                      }
                      switch (0i) {
                      default: {
                        if (!(then != 0i)) {
                          if (!((tc_isnan((forms[u32((r0 + 11i))] - eaves)) || tc_isnan(4.5f)) || ((forms[u32((r0 + 11i))] - eaves) <= 4.5f))) {
                            leaning = 1i;
                            break;
                          }
                        }
                        leaning = 0i;
                      }
                      }
                      switch (0i) {
                      default: {
                        switch (0i) {
                        default: {
                          v2200 = blank != 0i;  // City.java:1199
                          if (!v2200) {
                            switch (0i) {
                            default: {
                              if (!((tc_isnan(v_4) || tc_isnan((eaves + 0.05f))) || (v_4 <= (eaves + 0.05f)))) {
                                if (leaning == 0i) {
                                  break;
                                }
                              }
                              if ((tc_isnan(step_6) || tc_isnan(tc_fmin(4.5f, (f32(walls[u32(((skin_2 * 16i) + 3i))]) / 1000.0f) + ((0.6f * f32(walls[u32(((skin_2 * 16i) + 2i))])) / 1000.0f)))) || (step_6 >= tc_fmin(4.5f, (f32(walls[u32(((skin_2 * 16i) + 3i))]) / 1000.0f) + ((0.6f * f32(walls[u32(((skin_2 * 16i) + 2i))])) / 1000.0f)))) {
                                jump = 9i; break;
                              }
                            }
                            }
                            if (jump == 9i) {
                              jump = 0i;
                              break;
                            }
                            simple = 1i;
                            jump = 10i; break;
                          }
                        }
                        }
                        if (jump == 10i) {
                          jump = 0i;
                          break;
                        }
                        simple = 0i;
                      }
                      }
                      forms_val_8 = forms[u32((r0 + 16i))];  // City.java:1200
                      ends = f32(walls[u32(((skin_2 * 16i) + 1i))] + walls[u32(((skin_2 * 16i) + 3i))]) / 1000.0f;  // City.java:747
                      floor_4 = f32(walls[u32(((skin_2 * 16i) + 2i))]) / 1000.0f;  // City.java:748
                      floors = tc_fmax(0.0f, floor(((forms_val_8 - ends) / floor_4) + 0.5f));  // City.java:749
                      max_37 = tc_fmax(0.7f, tc_fmin(1.35f, forms_val_8 / (ends + (floors * floor_4))));  // City.java:750
                      if ((tc_isnan(run) || tc_isnan((0.55f * bay))) || (run >= (0.55f * bay))) {
                        many_4 = f32(walls[u32(((skin_2 * 16i) + 5i))]);  // City.java:738
                        bay_1 = (f32(walls[u32((skin_2 * 16i))]) / 1000.0f) / many_4;  // City.java:739
                        bays = tc_fmax(1.0f, floor((run / bay_1) + 0.5f));  // City.java:740
                        before_7 = floor(0.5f * (many_4 - bays));  // City.java:741
                        v2265 = ((u_4 * bays) * bay_1) / run;  // City.java:742
                        if ((tc_isnan(before_7) || tc_isnan(0.0f)) || (before_7 >= 0.0f)) {
                          v4667 = 0.0f;
                        } else {
                          v4667 = many_4 * floor(1.0f - (before_7 / many_4));
                        }
                        along_4 = v2265 + ((before_7 + v4667) * bay_1);
                      } else {
                        along_4 = (u_4 - (0.5f * run)) + (f32(walls[u32((skin_2 * 16i))]) / 1000.0f);
                      }
                      v2267 = blank == 0i;  // City.java:1203
                      if (v2267) {
                        if (simple == 0i) {
                          switch (0i) {
                          default: {
                            into = 1.0f / tc_fmax(0.12f, facing);  // City.java:1208
                            sunInto = (nx_5 * lx) + (ny_6 * ly);  // City.java:1209
                            if (!((tc_isnan(sunInto) || tc_isnan(0.02f)) || (sunInto <= 0.02f))) {
                              if (!v242) {
                                sunSide = 1i;
                                break;
                              }
                            }
                            sunSide = 0i;
                          }
                          }
                          sunOut = 1.0f / tc_fmax(0.12f, sunInto);  // City.java:1211
                          v2363 = v_4 / max_37;  // City.java:1212
                          if (leaning == 0i) {
                            v2366 = eaves / max_37;
                          } else {
                            v2366 = 1.0e9f;
                          }
                          v2372 = pixel * (0.6f + (0.4f / tc_fmax(0.15f, facing)));  // City.java:1212
                          v2376 = ((dy_2 * nx_5) - (dx_2 * ny_6)) * into;  // City.java:1212
                          v2377 = dz_2 * into;  // City.java:1212
                          v2381 = ((ly * nx_5) - (lx * ny_6)) * sunOut;  // City.java:1212
                          v2382 = lz * sunOut;  // City.java:1212
                          wide_2 = f32(walls[u32((skin_2 * 16i))]) / 1000.0f;  // City.java:769
                          base = f32(walls[u32(((skin_2 * 16i) + 1i))]) / 1000.0f;  // City.java:770
                          floor_7 = f32(walls[u32(((skin_2 * 16i) + 2i))]) / 1000.0f;  // City.java:771
                          crown = f32(walls[u32(((skin_2 * 16i) + 3i))]) / 1000.0f;  // City.java:772
                          many_5 = f32(walls[u32(((skin_2 * 16i) + 4i))]);  // City.java:773
                          all_5 = (base + (many_5 * floor_7)) + crown;  // City.java:774
                          if ((tc_isnan(v2366) || tc_isnan((base + (0.6f * crown)))) || (v2366 <= (base + (0.6f * crown)))) {
                            top = v2366;
                            w_6 = v2363;
                          } else {
                            if ((tc_isnan(v2366) || tc_isnan(1.0e9f)) || (v2366 >= 1.0e9f)) {
                              top = v2366;
                              w_6 = v2363;
                            } else {
                              floors_1 = tc_fmax(0.0f, floor((((v2366 - base) - crown) / floor_7) + 0.5f));  // City.java:777
                              even = base + (tc_fmax(0.0f, floors_1 - 2.0f) * floor_7);  // City.java:778
                              whole = (base + (floors_1 * floor_7)) + crown;  // City.java:779
                              if ((tc_isnan(v2363) || tc_isnan(even)) || (v2363 <= even)) {
                                w_5 = v2363;
                              } else {
                                w_5 = even + (((v2363 - even) * (whole - even)) / (v2366 - even));
                              }
                              top = whole;
                              w_6 = w_5;
                            }
                          }
                          switch (0i) {
                          default: {
                            if (!((tc_isnan(top) || tc_isnan((base + crown))) || (top < (base + crown)))) {
                              if (!((tc_isnan(w_6) || tc_isnan((top - crown))) || (w_6 <= (top - crown)))) {
                                y_7 = all_5 - tc_fmax(0.0f, top - w_6);  // City.java:784
                                break;
                              }
                            }
                            if ((tc_isnan(w_6) || tc_isnan(base)) || (w_6 <= base)) {
                              y_7 = v2363;
                            } else {
                              m_2 = (w_6 - base) / floor_7;  // City.java:786
                              y_7 = base + ((m_2 - (many_5 * floor(m_2 / many_5))) * floor_7);  // City.java:787
                            }
                          }
                          }
                          v4933 = along_4 / wide_2;  // City.java:789
                          v4935 = v4933 - floor(v4933);  // City.java:62
                          py_1 = 1.0f - (y_7 / all_5);  // City.java:790
                          max_39 = tc_fmax(0.0f, tc_fmin(1.0f, (v2372 - 0.07f) / 0.089999996f));  // City.java:43
                          strong = (f32(walls[u32(((skin_2 * 16i) + 6i))]) / 100.0f) * (1.0f - ((max_39 * max_39) * (3.0f - (2.0f * max_39))));  // City.java:791
                          if ((tc_isnan(strong) || tc_isnan(0.0f)) || (strong <= 0.0f)) {
                            sun_6 = 1.0f;
                            open_1 = 1.0f;
                            turned_1 = 32896.0f;
                            colorX_1 = v4935;
                            colorY_1 = py_1;
                          } else {
                            if ((tc_isnan(v2372) || tc_isnan(0.035f)) || (v2372 >= 0.035f)) {
                              if ((tc_isnan(v2372) || tc_isnan(0.07f)) || (v2372 >= 0.07f)) {
                                size_1 = 2i;
                              } else {
                                size_1 = 1i;
                              }
                            } else {
                              size_1 = 0i;
                            }
                            dw = 640i >> (u32(size_1) & 31u);  // City.java:799
                            dh = 480i >> (u32(size_1) & 31u);  // City.java:800
                            walls_val = walls[u32(((skin_2 * 16i) + 7i))];  // City.java:801
                            if (size_1 <= 0i) {
                              v4965 = 0i;
                            } else {
                              v4965 = 307200i;
                            }
                            v4966 = walls_val + v4965;  // City.java:801
                            if (size_1 <= 1i) {
                              v4969 = 0i;
                            } else {
                              v4969 = 76800i;
                            }
                            at_34 = v4966 + v4969;  // City.java:801
                            deep = 0.28f * strong;  // City.java:802
                            stepX = (v2376 * deep) / wide_2;  // City.java:803
                            stepY = ((-v2377) * deep) / all_5;  // City.java:804
                            steps = 4i + tc_f2i(tc_fmin(8.0f, 2.0f * (abs(v2376) + abs(v2377))));  // City.java:806
                            v4981 = f32(dw);  // City.java:755
                            v4983 = v4981 - 1.01f;  // City.java:755
                            gx_20 = tc_fmax(0.0f, tc_fmin(v4983, ((v4935 - floor(v4935)) * v4981) - 0.5f));  // City.java:755
                            v4989 = f32(dh);  // City.java:756
                            v4990 = v4989 - 1.01f;  // City.java:756
                            gy_20 = tc_fmax(0.0f, tc_fmin(v4990, (py_1 * v4989) - 0.5f));  // City.java:756
                            ix_33 = tc_f2i(gx_20);  // City.java:757
                            iy_33 = tc_f2i(gy_20);  // City.java:758
                            fx_46 = gx_20 - f32(ix_33);  // City.java:759
                            fy_46 = gy_20 - f32(iy_33);  // City.java:760
                            at_35 = (at_34 + (iy_33 * dw)) + ix_33;  // City.java:761
                            v5002 = 1.0f - fx_46;  // City.java:762
                            a_29 = (f32(walls[u32(at_35)] & 255i) * v5002) + (f32(walls[u32((at_35 + 1i))] & 255i) * fx_46);  // City.java:762
                            b_33 = (f32(walls[u32((at_35 + dw))] & 255i) * v5002) + (f32(walls[u32(((at_35 + dw) + 1i))] & 255i) * fx_46);  // City.java:763
                            if ((tc_isnan((((a_29 * (1.0f - fy_46)) + (b_33 * fy_46)) / 255.0f)) || tc_isnan(1.0f)) || ((((a_29 * (1.0f - fy_46)) + (b_33 * fy_46)) / 255.0f) >= 1.0f)) {
                              go_10 = 0i;
                            } else {
                              go_10 = 1i;
                            }
                            v5028 = f32(steps);  // City.java:811
                            i_9 = 1i;
                            go_11 = go_10;
                            last_8 = 0.0f;
                            in_2 = 0.0f;
                            loop {
                              if (i_9 > steps) {
                                break;
                              } else {
                                if (go_11 == 0i) {
                                  break;
                                } else {
                                  switch (0i) {
                                  default: {
                                    f = f32(i_9) / v5028;  // City.java:811
                                    v5033 = v4935 + (f * stepX);  // City.java:812
                                    gx_21 = tc_fmax(0.0f, tc_fmin(v4983, ((v5033 - floor(v5033)) * v4981) - 0.5f));  // City.java:755
                                    gy_21 = tc_fmax(0.0f, tc_fmin(v4990, ((py_1 + (f * stepY)) * v4989) - 0.5f));  // City.java:756
                                    ix_34 = tc_f2i(gx_21);  // City.java:757
                                    iy_34 = tc_f2i(gy_21);  // City.java:758
                                    fx_47 = gx_21 - f32(ix_34);  // City.java:759
                                    fy_47 = gy_21 - f32(iy_34);  // City.java:760
                                    at_36 = (at_34 + (iy_34 * dw)) + ix_34;  // City.java:761
                                    v5052 = 1.0f - fx_47;  // City.java:762
                                    a_30 = (f32(walls[u32(at_36)] & 255i) * v5052) + (f32(walls[u32((at_36 + 1i))] & 255i) * fx_47);  // City.java:762
                                    b_34 = (f32(walls[u32((at_36 + dw))] & 255i) * v5052) + (f32(walls[u32(((at_36 + dw) + 1i))] & 255i) * fx_47);  // City.java:763
                                    now_11 = (1.0f - (((a_30 * (1.0f - fy_47)) + (b_34 * fy_47)) / 255.0f)) - f;  // City.java:812
                                    if (!(now_11 <= 0.0f)) {
                                      if (i_9 != steps) {
                                        go_12 = go_11;
                                        last_9 = f;
                                        in_3 = in_2;
                                        break;
                                      }
                                    }
                                    go_12 = 0i;
                                    last_9 = last_8;
                                    in_3 = f;
                                  }
                                  }
                                  i_9 = i_9 + 1i;  // City.java:810
                                  go_11 = go_12;
                                  last_8 = last_9;
                                  in_2 = in_3;
                                }
                              }
                            }
                            i_10 = 0i;
                            last_10 = last_8;
                            in_4 = in_2;
                            loop {
                              if (i_10 >= 5i) {
                                break;
                              } else {
                                f_1 = 0.5f * (last_10 + in_4);  // City.java:821
                                v5083 = v4935 + (f_1 * stepX);  // City.java:822
                                gx_22 = tc_fmax(0.0f, tc_fmin(v4983, ((v5083 - floor(v5083)) * v4981) - 0.5f));  // City.java:755
                                gy_22 = tc_fmax(0.0f, tc_fmin(v4990, ((py_1 + (f_1 * stepY)) * v4989) - 0.5f));  // City.java:756
                                ix_35 = tc_f2i(gx_22);  // City.java:757
                                iy_35 = tc_f2i(gy_22);  // City.java:758
                                fx_48 = gx_22 - f32(ix_35);  // City.java:759
                                fy_48 = gy_22 - f32(iy_35);  // City.java:760
                                at_37 = (at_34 + (iy_35 * dw)) + ix_35;  // City.java:761
                                v5102 = 1.0f - fx_48;  // City.java:762
                                a_31 = (f32(walls[u32(at_37)] & 255i) * v5102) + (f32(walls[u32((at_37 + 1i))] & 255i) * fx_48);  // City.java:762
                                b_35 = (f32(walls[u32((at_37 + dw))] & 255i) * v5102) + (f32(walls[u32(((at_37 + dw) + 1i))] & 255i) * fx_48);  // City.java:763
                                if ((tc_isnan(((1.0f - (((a_31 * (1.0f - fy_48)) + (b_35 * fy_48)) / 255.0f)) - f_1)) || tc_isnan(0.0f)) || (((1.0f - (((a_31 * (1.0f - fy_48)) + (b_35 * fy_48)) / 255.0f)) - f_1) > 0.0f)) {
                                  last_11 = f_1;
                                  in_5 = in_4;
                                } else {
                                  last_11 = last_10;
                                  in_5 = f_1;
                                }
                                i_10 = i_10 + 1i;  // City.java:820
                                last_10 = last_11;
                                in_4 = in_5;
                              }
                            }
                            switch (0i) {
                            default: {
                              v5131 = v4935 + (in_4 * stepX);  // City.java:828
                              v5133 = v5131 - floor(v5131);  // City.java:62
                              py_2 = tc_fmax(0.0f, tc_fmin(1.0f, py_1 + (in_4 * stepY)));  // City.java:829
                              gx_23 = tc_fmax(0.0f, tc_fmin(v4983, (v5133 * v4981) - 0.5f));  // City.java:697
                              gy_23 = tc_fmax(0.0f, tc_fmin(v4990, (py_2 * v4989) - 0.5f));  // City.java:698
                              ix_36 = tc_f2i(gx_23);  // City.java:699
                              iy_36 = tc_f2i(gy_23);  // City.java:700
                              fx_49 = gx_23 - f32(ix_36);  // City.java:701
                              fy_49 = gy_23 - f32(iy_36);  // City.java:702
                              at_38 = (at_34 + (iy_36 * dw)) + ix_36;  // City.java:703
                              a_32 = walls[u32(at_38)];  // City.java:704
                              b_36 = walls[u32((at_38 + 1i))];  // City.java:705
                              c_1 = walls[u32((at_38 + dw))];  // City.java:706
                              d_2 = walls[u32(((at_38 + dw) + 1i))];  // City.java:707
                              v5156 = 1.0f - fx_49;  // City.java:710
                              up_5 = (f32(a_32 & 255i) * v5156) + (f32(b_36 & 255i) * fx_49);  // City.java:710
                              down_4 = (f32(c_1 & 255i) * v5156) + (f32(d_2 & 255i) * fx_49);  // City.java:711
                              v5167 = 1.0f - fy_49;  // City.java:712
                              up_6 = (f32((a_32 >> 8u) & 255i) * v5156) + (f32((b_36 >> 8u) & 255i) * fx_49);  // City.java:710
                              down_5 = (f32((c_1 >> 8u) & 255i) * v5156) + (f32((d_2 >> 8u) & 255i) * fx_49);  // City.java:711
                              all_6 = tc_f2i(((up_5 * v5167) + (down_4 * fy_49)) + 0.5f) | (tc_f2i(((up_6 * v5167) + (down_5 * fy_49)) + 0.5f) << 8u);  // City.java:712
                              up_7 = (f32((a_32 >> 16u) & 255i) * v5156) + (f32((b_36 >> 16u) & 255i) * fx_49);  // City.java:710
                              down_6 = (f32((c_1 >> 16u) & 255i) * v5156) + (f32((d_2 >> 16u) & 255i) * fx_49);  // City.java:711
                              all_7 = all_6 | (tc_f2i(((up_7 * v5167) + (down_6 * fy_49)) + 0.5f) << 16u);  // City.java:712
                              up_8 = (f32((a_32 >> 24u) & 255i) * v5156) + (f32((b_36 >> 24u) & 255i) * fx_49);  // City.java:710
                              down_7 = (f32((c_1 >> 24u) & 255i) * v5156) + (f32((d_2 >> 24u) & 255i) * fx_49);  // City.java:711
                              all_8 = all_7 | (tc_f2i(((up_8 * v5167) + (down_7 * fy_49)) + 0.5f) << 24u);  // City.java:712
                              stands = f32(all_8 & 255i) / 255.0f;  // City.java:831
                              v5243 = f32((all_8 >> 8u) & 255i);  // City.java:832
                              sideways = (v5243 - 128.0f) / 127.0f;  // City.java:832
                              v5248 = f32((all_8 >> 16u) & 255i);  // City.java:833
                              upward = (v5248 - 128.0f) / 127.0f;  // City.java:833
                              if (!((tc_isnan(((sideways * sideways) + (upward * upward))) || tc_isnan(0.3f)) || (((sideways * sideways) + (upward * upward)) <= 0.3f))) {
                                if (!((tc_isnan(in_4) || tc_isnan(0.0f)) || (in_4 <= 0.0f))) {
                                  away = 0.045f / tc_fmax(0.045f, sqrt((v2376 * v2376) + (v2377 * v2377)));  // City.java:835
                                  v5264 = v5133 + ((away * v2376) / wide_2);  // City.java:836
                                  colorY = tc_fmax(0.0f, tc_fmin(1.0f, py_2 - ((away * v2377) / all_5)));  // City.java:837
                                  colorX = v5264 - floor(v5264);
                                  break;
                                }
                              }
                              colorX = v5133;
                              colorY = py_2;
                            }
                            }
                            open = 1.0f - (strong * tc_fmax(0.0f, tc_fmin(1.0f, 1.5f * ((f32((all_8 >> 24u) & 255i) / 255.0f) - stands))));  // City.java:842
                            turned = (v5243 * 256.0f) + v5248;  // City.java:843
                            if (sunSide == 0i) {
                              sun_6 = 1.0f;
                              open_1 = open;
                              turned_1 = turned;
                              colorX_1 = colorX;
                              colorY_1 = colorY;
                            } else {
                              v5285 = 1.0f - stands;  // City.java:846
                              f_2 = 0.16666667f * v5285;  // City.java:846
                              v5292 = v5133 + (((f_2 * v2381) * deep) / wide_2);  // City.java:847
                              gx_24 = tc_fmax(0.0f, tc_fmin(v4983, ((v5292 - floor(v5292)) * v4981) - 0.5f));  // City.java:755
                              gy_24 = tc_fmax(0.0f, tc_fmin(v4990, ((py_2 - (((f_2 * v2382) * deep) / all_5)) * v4989) - 0.5f));  // City.java:756
                              ix_37 = tc_f2i(gx_24);  // City.java:757
                              iy_37 = tc_f2i(gy_24);  // City.java:758
                              fx_50 = gx_24 - f32(ix_37);  // City.java:759
                              fy_50 = gy_24 - f32(iy_37);  // City.java:760
                              at_39 = (at_34 + (iy_37 * dw)) + ix_37;  // City.java:761
                              v5313 = 1.0f - fx_50;  // City.java:762
                              a_33 = (f32(walls[u32(at_39)] & 255i) * v5313) + (f32(walls[u32((at_39 + 1i))] & 255i) * fx_50);  // City.java:762
                              b_37 = (f32(walls[u32((at_39 + dw))] & 255i) * v5313) + (f32(walls[u32(((at_39 + dw) + 1i))] & 255i) * fx_50);  // City.java:763
                              above_3 = ((stands + f_2) + 0.03f) - (((a_33 * (1.0f - fy_50)) + (b_37 * fy_50)) / 255.0f);  // City.java:847
                              sun = tc_fmin(1.0f, tc_fmax(0.0f, tc_fmin(1.0f, 1.0f + (above_3 * 9.0f))));  // City.java:848
                              f_3 = 0.33333334f * v5285;  // City.java:846
                              v5349 = v5133 + (((f_3 * v2381) * deep) / wide_2);  // City.java:847
                              gx_25 = tc_fmax(0.0f, tc_fmin(v4983, ((v5349 - floor(v5349)) * v4981) - 0.5f));  // City.java:755
                              gy_25 = tc_fmax(0.0f, tc_fmin(v4990, ((py_2 - (((f_3 * v2382) * deep) / all_5)) * v4989) - 0.5f));  // City.java:756
                              ix_38 = tc_f2i(gx_25);  // City.java:757
                              iy_38 = tc_f2i(gy_25);  // City.java:758
                              fx_51 = gx_25 - f32(ix_38);  // City.java:759
                              fy_51 = gy_25 - f32(iy_38);  // City.java:760
                              at_40 = (at_34 + (iy_38 * dw)) + ix_38;  // City.java:761
                              v5370 = 1.0f - fx_51;  // City.java:762
                              a_34 = (f32(walls[u32(at_40)] & 255i) * v5370) + (f32(walls[u32((at_40 + 1i))] & 255i) * fx_51);  // City.java:762
                              b_38 = (f32(walls[u32((at_40 + dw))] & 255i) * v5370) + (f32(walls[u32(((at_40 + dw) + 1i))] & 255i) * fx_51);  // City.java:763
                              above_4 = ((stands + f_3) + 0.03f) - (((a_34 * (1.0f - fy_51)) + (b_38 * fy_51)) / 255.0f);  // City.java:847
                              sun_1 = tc_fmin(sun, tc_fmax(0.0f, tc_fmin(1.0f, 1.0f + (above_4 * 9.0f))));  // City.java:848
                              f_4 = 0.5f * v5285;  // City.java:846
                              v5404 = v5133 + (((f_4 * v2381) * deep) / wide_2);  // City.java:847
                              gx_26 = tc_fmax(0.0f, tc_fmin(v4983, ((v5404 - floor(v5404)) * v4981) - 0.5f));  // City.java:755
                              gy_26 = tc_fmax(0.0f, tc_fmin(v4990, ((py_2 - (((f_4 * v2382) * deep) / all_5)) * v4989) - 0.5f));  // City.java:756
                              ix_39 = tc_f2i(gx_26);  // City.java:757
                              iy_39 = tc_f2i(gy_26);  // City.java:758
                              fx_52 = gx_26 - f32(ix_39);  // City.java:759
                              fy_52 = gy_26 - f32(iy_39);  // City.java:760
                              at_41 = (at_34 + (iy_39 * dw)) + ix_39;  // City.java:761
                              v5425 = 1.0f - fx_52;  // City.java:762
                              a_35 = (f32(walls[u32(at_41)] & 255i) * v5425) + (f32(walls[u32((at_41 + 1i))] & 255i) * fx_52);  // City.java:762
                              b_39 = (f32(walls[u32((at_41 + dw))] & 255i) * v5425) + (f32(walls[u32(((at_41 + dw) + 1i))] & 255i) * fx_52);  // City.java:763
                              above_5 = ((stands + f_4) + 0.03f) - (((a_35 * (1.0f - fy_52)) + (b_39 * fy_52)) / 255.0f);  // City.java:847
                              sun_2 = tc_fmin(sun_1, tc_fmax(0.0f, tc_fmin(1.0f, 1.0f + (above_5 * 9.0f))));  // City.java:848
                              f_5 = 0.6666667f * v5285;  // City.java:846
                              v5460 = v5133 + (((f_5 * v2381) * deep) / wide_2);  // City.java:847
                              gx_27 = tc_fmax(0.0f, tc_fmin(v4983, ((v5460 - floor(v5460)) * v4981) - 0.5f));  // City.java:755
                              gy_27 = tc_fmax(0.0f, tc_fmin(v4990, ((py_2 - (((f_5 * v2382) * deep) / all_5)) * v4989) - 0.5f));  // City.java:756
                              ix_40 = tc_f2i(gx_27);  // City.java:757
                              iy_40 = tc_f2i(gy_27);  // City.java:758
                              fx_53 = gx_27 - f32(ix_40);  // City.java:759
                              fy_53 = gy_27 - f32(iy_40);  // City.java:760
                              at_42 = (at_34 + (iy_40 * dw)) + ix_40;  // City.java:761
                              v5481 = 1.0f - fx_53;  // City.java:762
                              a_36 = (f32(walls[u32(at_42)] & 255i) * v5481) + (f32(walls[u32((at_42 + 1i))] & 255i) * fx_53);  // City.java:762
                              b_40 = (f32(walls[u32((at_42 + dw))] & 255i) * v5481) + (f32(walls[u32(((at_42 + dw) + 1i))] & 255i) * fx_53);  // City.java:763
                              above_6 = ((stands + f_5) + 0.03f) - (((a_36 * (1.0f - fy_53)) + (b_40 * fy_53)) / 255.0f);  // City.java:847
                              sun_3 = tc_fmin(sun_2, tc_fmax(0.0f, tc_fmin(1.0f, 1.0f + (above_6 * 9.0f))));  // City.java:848
                              f_6 = 0.8333333f * v5285;  // City.java:846
                              v5516 = v5133 + (((f_6 * v2381) * deep) / wide_2);  // City.java:847
                              gx_28 = tc_fmax(0.0f, tc_fmin(v4983, ((v5516 - floor(v5516)) * v4981) - 0.5f));  // City.java:755
                              gy_28 = tc_fmax(0.0f, tc_fmin(v4990, ((py_2 - (((f_6 * v2382) * deep) / all_5)) * v4989) - 0.5f));  // City.java:756
                              ix_41 = tc_f2i(gx_28);  // City.java:757
                              iy_41 = tc_f2i(gy_28);  // City.java:758
                              fx_54 = gx_28 - f32(ix_41);  // City.java:759
                              fy_54 = gy_28 - f32(iy_41);  // City.java:760
                              at_43 = (at_34 + (iy_41 * dw)) + ix_41;  // City.java:761
                              v5537 = 1.0f - fx_54;  // City.java:762
                              a_37 = (f32(walls[u32(at_43)] & 255i) * v5537) + (f32(walls[u32((at_43 + 1i))] & 255i) * fx_54);  // City.java:762
                              b_41 = (f32(walls[u32((at_43 + dw))] & 255i) * v5537) + (f32(walls[u32(((at_43 + dw) + 1i))] & 255i) * fx_54);  // City.java:763
                              above_7 = ((stands + f_6) + 0.03f) - (((a_37 * (1.0f - fy_54)) + (b_41 * fy_54)) / 255.0f);  // City.java:847
                              sun_4 = tc_fmin(sun_3, tc_fmax(0.0f, tc_fmin(1.0f, 1.0f + (above_7 * 9.0f))));  // City.java:848
                              v5571 = v5133 + (((v5285 * v2381) * deep) / wide_2);  // City.java:847
                              gx_29 = tc_fmax(0.0f, tc_fmin(v4983, ((v5571 - floor(v5571)) * v4981) - 0.5f));  // City.java:755
                              gy_29 = tc_fmax(0.0f, tc_fmin(v4990, ((py_2 - (((v5285 * v2382) * deep) / all_5)) * v4989) - 0.5f));  // City.java:756
                              ix_42 = tc_f2i(gx_29);  // City.java:757
                              iy_42 = tc_f2i(gy_29);  // City.java:758
                              fx_55 = gx_29 - f32(ix_42);  // City.java:759
                              fy_55 = gy_29 - f32(iy_42);  // City.java:760
                              at_44 = (at_34 + (iy_42 * dw)) + ix_42;  // City.java:761
                              v5592 = 1.0f - fx_55;  // City.java:762
                              a_38 = (f32(walls[u32(at_44)] & 255i) * v5592) + (f32(walls[u32((at_44 + 1i))] & 255i) * fx_55);  // City.java:762
                              b_42 = (f32(walls[u32((at_44 + dw))] & 255i) * v5592) + (f32(walls[u32(((at_44 + dw) + 1i))] & 255i) * fx_55);  // City.java:763
                              above_8 = ((stands + v5285) + 0.03f) - (((a_38 * (1.0f - fy_55)) + (b_42 * fy_55)) / 255.0f);  // City.java:847
                              sun_5 = tc_fmin(sun_4, tc_fmax(0.0f, tc_fmin(1.0f, 1.0f + (above_8 * 9.0f))));  // City.java:848
                              sun_6 = 1.0f + ((sun_5 - 1.0f) * strong);
                              open_1 = open;
                              turned_1 = turned;
                              colorX_1 = colorX;
                              colorY_1 = colorY;
                            }
                          }
                          light[u32((3i * id))] = sun_6;  // City.java:853
                          light[u32(((3i * id) + 1i))] = open_1;  // City.java:854
                          light[u32(((3i * id) + 2i))] = turned_1;  // City.java:855
                          level = tc_fmax(0.0f, tc_fmin(3.99f, log(tc_fmax(1.0f, (0.75f * v2372) * tc_fmax(1280.0f / wide_2, 960.0f / all_5))) * 1.4427f));  // City.java:856
                          l = tc_f2i(level);  // City.java:857
                          from_7 = 2048i + (skin_2 * 1636800i);  // City.java:858
                          i_11 = 0i;
                          loop {
                            if (i_11 >= l) {
                              break;
                            } else {
                              from_7 = from_7 + ((1280i >> (u32(i_11) & 31u)) * (960i >> (u32(i_11) & 31u)));  // City.java:860
                              i_11 = i_11 + 1i;  // City.java:859
                            }
                          }
                          v5648 = 1280i >> (u32(l) & 31u);  // City.java:862
                          v5650 = 960i >> (u32(l) & 31u);  // City.java:862
                          v5651 = f32(v5648);  // City.java:697
                          gx_30 = tc_fmax(0.0f, tc_fmin(v5651 - 1.01f, (colorX_1 * v5651) - 0.5f));  // City.java:697
                          v5657 = f32(v5650);  // City.java:698
                          gy_30 = tc_fmax(0.0f, tc_fmin(v5657 - 1.01f, (colorY_1 * v5657) - 0.5f));  // City.java:698
                          ix_43 = tc_f2i(gx_30);  // City.java:699
                          iy_43 = tc_f2i(gy_30);  // City.java:700
                          fx_56 = gx_30 - f32(ix_43);  // City.java:701
                          fy_56 = gy_30 - f32(iy_43);  // City.java:702
                          at_45 = (from_7 + (iy_43 * v5648)) + ix_43;  // City.java:703
                          a_39 = walls[u32(at_45)];  // City.java:704
                          b_43 = walls[u32((at_45 + 1i))];  // City.java:705
                          c_2 = walls[u32((at_45 + v5648))];  // City.java:706
                          d_3 = walls[u32(((at_45 + v5648) + 1i))];  // City.java:707
                          v5675 = 1.0f - fx_56;  // City.java:710
                          up_9 = (f32(a_39 & 255i) * v5675) + (f32(b_43 & 255i) * fx_56);  // City.java:710
                          down_8 = (f32(c_2 & 255i) * v5675) + (f32(d_3 & 255i) * fx_56);  // City.java:711
                          v5686 = 1.0f - fy_56;  // City.java:712
                          up_10 = (f32((a_39 >> 8u) & 255i) * v5675) + (f32((b_43 >> 8u) & 255i) * fx_56);  // City.java:710
                          down_9 = (f32((c_2 >> 8u) & 255i) * v5675) + (f32((d_3 >> 8u) & 255i) * fx_56);  // City.java:711
                          all_9 = tc_f2i(((up_9 * v5686) + (down_8 * fy_56)) + 0.5f) | (tc_f2i(((up_10 * v5686) + (down_9 * fy_56)) + 0.5f) << 8u);  // City.java:712
                          up_11 = (f32((a_39 >> 16u) & 255i) * v5675) + (f32((b_43 >> 16u) & 255i) * fx_56);  // City.java:710
                          down_10 = (f32((c_2 >> 16u) & 255i) * v5675) + (f32((d_3 >> 16u) & 255i) * fx_56);  // City.java:711
                          all_10 = all_9 | (tc_f2i(((up_11 * v5686) + (down_10 * fy_56)) + 0.5f) << 16u);  // City.java:712
                          up_12 = (f32((a_39 >> 24u) & 255i) * v5675) + (f32((b_43 >> 24u) & 255i) * fx_56);  // City.java:710
                          down_11 = (f32((c_2 >> 24u) & 255i) * v5675) + (f32((d_3 >> 24u) & 255i) * fx_56);  // City.java:711
                          all_11 = all_10 | (tc_f2i(((up_12 * v5686) + (down_11 * fy_56)) + 0.5f) << 24u);  // City.java:712
                          v5760 = l + 1i;  // City.java:863
                          v5761 = 1280i >> (u32(v5760) & 31u);  // City.java:863
                          v5763 = f32(v5761);  // City.java:697
                          gx_31 = tc_fmax(0.0f, tc_fmin(v5763 - 1.01f, (colorX_1 * v5763) - 0.5f));  // City.java:697
                          v5768 = f32(960i >> (u32(v5760) & 31u));  // City.java:698
                          gy_31 = tc_fmax(0.0f, tc_fmin(v5768 - 1.01f, (colorY_1 * v5768) - 0.5f));  // City.java:698
                          ix_44 = tc_f2i(gx_31);  // City.java:699
                          iy_44 = tc_f2i(gy_31);  // City.java:700
                          fx_57 = gx_31 - f32(ix_44);  // City.java:701
                          fy_57 = gy_31 - f32(iy_44);  // City.java:702
                          at_46 = ((from_7 + (v5648 * v5650)) + (iy_44 * v5761)) + ix_44;  // City.java:703
                          a_40 = walls[u32(at_46)];  // City.java:704
                          b_44 = walls[u32((at_46 + 1i))];  // City.java:705
                          c_3 = walls[u32((at_46 + v5761))];  // City.java:706
                          d_4 = walls[u32(((at_46 + v5761) + 1i))];  // City.java:707
                          v5786 = 1.0f - fx_57;  // City.java:710
                          up_13 = (f32(a_40 & 255i) * v5786) + (f32(b_44 & 255i) * fx_57);  // City.java:710
                          down_12 = (f32(c_3 & 255i) * v5786) + (f32(d_4 & 255i) * fx_57);  // City.java:711
                          v5797 = 1.0f - fy_57;  // City.java:712
                          up_14 = (f32((a_40 >> 8u) & 255i) * v5786) + (f32((b_44 >> 8u) & 255i) * fx_57);  // City.java:710
                          down_13 = (f32((c_3 >> 8u) & 255i) * v5786) + (f32((d_4 >> 8u) & 255i) * fx_57);  // City.java:711
                          all_12 = tc_f2i(((up_13 * v5797) + (down_12 * fy_57)) + 0.5f) | (tc_f2i(((up_14 * v5797) + (down_13 * fy_57)) + 0.5f) << 8u);  // City.java:712
                          up_15 = (f32((a_40 >> 16u) & 255i) * v5786) + (f32((b_44 >> 16u) & 255i) * fx_57);  // City.java:710
                          down_14 = (f32((c_3 >> 16u) & 255i) * v5786) + (f32((d_4 >> 16u) & 255i) * fx_57);  // City.java:711
                          all_13 = all_12 | (tc_f2i(((up_15 * v5797) + (down_14 * fy_57)) + 0.5f) << 16u);  // City.java:712
                          up_16 = (f32((a_40 >> 24u) & 255i) * v5786) + (f32((b_44 >> 24u) & 255i) * fx_57);  // City.java:710
                          down_15 = (f32((c_3 >> 24u) & 255i) * v5786) + (f32((d_4 >> 24u) & 255i) * fx_57);  // City.java:711
                          all_14 = all_13 | (tc_f2i(((up_16 * v5797) + (down_15 * fy_57)) + 0.5f) << 24u);  // City.java:712
                          f_7 = level - f32(l);  // City.java:864
                          v5872 = 1.0f - f_7;  // City.java:867
                          is_30 = tc_f2i(((f32(all_11 & 255i) * v5872) + (f32(all_14 & 255i) * f_7)) + 0.5f) | (tc_f2i(((f32((all_11 >> 8u) & 255i) * v5872) + (f32((all_14 >> 8u) & 255i) * f_7)) + 0.5f) << 8u);  // City.java:867
                          is_31 = is_30 | (tc_f2i(((f32((all_11 >> 16u) & 255i) * v5872) + (f32((all_14 >> 16u) & 255i) * f_7)) + 0.5f) << 16u);  // City.java:867
                          color = is_31 | (tc_f2i(((f32((all_11 >> 24u) & 255i) * v5872) + (f32((all_14 >> 24u) & 255i) * f_7)) + 0.5f) << 24u);  // City.java:867
                          sunny = light[u32((3i * id))];  // City.java:1213
                          open_2 = light[u32(((3i * id) + 1i))];  // City.java:1214
                          turned_2 = tc_f2i(light[u32(((3i * id) + 2i))]);  // City.java:1215
                          side = f32((turned_2 >> 8u) - 128i) / 127.0f;  // City.java:1216
                          leanX = v2144 * side;  // City.java:1217
                          leanY = nx_5 * side;  // City.java:1218
                          leanZ = f32((turned_2 & 255i) - 128i) / 127.0f;  // City.java:1219
                        } else {
                          from_2 = 2048i + (skin_2 * 1636800i);  // City.java:874
                          from_3 = from_2 + 1228800i;  // City.java:876
                          from_4 = from_3 + 307200i;  // City.java:876
                          from_5 = from_4 + 76800i;  // City.java:876
                          from_6 = from_5 + 19200i;  // City.java:876
                          i_8 = 0i;
                          r_9 = 0.0f;
                          g_6 = 0.0f;
                          b_31 = 0.0f;
                          loop {
                            if (i_8 >= 16i) {
                              break;
                            } else {
                              v4768 = i_8 % 4i;  // City.java:882
                              v4773 = i_8 / 4i;  // City.java:882
                              gx_19 = tc_fmax(0.0f, tc_fmin(78.99f, (((f32(v4768) + 0.5f) * 0.25f) * 80.0f) - 0.5f));  // City.java:697
                              gy_19 = tc_fmax(0.0f, tc_fmin(58.99f, (((f32(v4773) + 0.5f) * 0.25f) * 60.0f) - 0.5f));  // City.java:698
                              ix_32 = tc_f2i(gx_19);  // City.java:699
                              iy_32 = tc_f2i(gy_19);  // City.java:700
                              fx_45 = gx_19 - f32(ix_32);  // City.java:701
                              fy_45 = gy_19 - f32(iy_32);  // City.java:702
                              at_33 = (from_6 + (iy_32 * 80i)) + ix_32;  // City.java:703
                              a_28 = walls[u32(at_33)];  // City.java:704
                              b_32 = walls[u32((at_33 + 1i))];  // City.java:705
                              c = walls[u32((at_33 + 80i))];  // City.java:706
                              d_1 = walls[u32(((at_33 + 80i) + 1i))];  // City.java:707
                              v4800 = 1.0f - fx_45;  // City.java:710
                              up_1 = (f32(a_28 & 255i) * v4800) + (f32(b_32 & 255i) * fx_45);  // City.java:710
                              down = (f32(c & 255i) * v4800) + (f32(d_1 & 255i) * fx_45);  // City.java:711
                              v4811 = 1.0f - fy_45;  // City.java:712
                              up_2 = (f32((a_28 >> 8u) & 255i) * v4800) + (f32((b_32 >> 8u) & 255i) * fx_45);  // City.java:710
                              down_1 = (f32((c >> 8u) & 255i) * v4800) + (f32((d_1 >> 8u) & 255i) * fx_45);  // City.java:711
                              all_2 = tc_f2i(((up_1 * v4811) + (down * fy_45)) + 0.5f) | (tc_f2i(((up_2 * v4811) + (down_1 * fy_45)) + 0.5f) << 8u);  // City.java:712
                              up_3 = (f32((a_28 >> 16u) & 255i) * v4800) + (f32((b_32 >> 16u) & 255i) * fx_45);  // City.java:710
                              down_2 = (f32((c >> 16u) & 255i) * v4800) + (f32((d_1 >> 16u) & 255i) * fx_45);  // City.java:711
                              all_3 = all_2 | (tc_f2i(((up_3 * v4811) + (down_2 * fy_45)) + 0.5f) << 16u);  // City.java:712
                              up_4 = (f32((a_28 >> 24u) & 255i) * v4800) + (f32((b_32 >> 24u) & 255i) * fx_45);  // City.java:710
                              down_3 = (f32((c >> 24u) & 255i) * v4800) + (f32((d_1 >> 24u) & 255i) * fx_45);  // City.java:711
                              all_4 = all_3 | (tc_f2i(((up_4 * v4811) + (down_3 * fy_45)) + 0.5f) << 24u);  // City.java:712
                              r_9 = r_9 + (f32((all_4 >> 16u) & 255i) * 0.0625f);  // City.java:883
                              g_6 = g_6 + (f32((all_4 >> 8u) & 255i) * 0.0625f);  // City.java:884
                              b_31 = b_31 + (f32(all_4 & 255i) * 0.0625f);  // City.java:885
                              i_8 = i_8 + 1i;  // City.java:881
                            }
                          }
                          color = ((tc_f2i(r_9) << 16u) | (tc_f2i(g_6) << 8u)) | tc_f2i(b_31);
                          sunny = 1.0f;
                          leanX = 0.0f;
                          leanY = 0.0f;
                          leanZ = 0.0f;
                          open_2 = 1.0f;
                        }
                      } else {
                        v2269 = u_4 + 5000.0f;  // City.java:1204
                        v2275 = v2269 * 0.35f;  // City.java:678
                        v2280 = (v_4 * 0.25f) + (plot * 50.0f);  // City.java:678
                        bx_21 = floor(v2275);  // City.java:67
                        by_21 = floor(v2280);  // City.java:68
                        fx_43 = v2275 - bx_21;  // City.java:69
                        fy_43 = v2280 - by_21;  // City.java:70
                        fx_44 = (fx_43 * fx_43) * (3.0f - (2.0f * fx_43));  // City.java:71
                        fy_44 = (fy_43 * fy_43) * (3.0f - (2.0f * fy_43));  // City.java:72
                        ix_31 = tc_f2i(bx_21);  // City.java:73
                        iy_31 = tc_f2i(by_21);  // City.java:74
                        ix_off_12 = ix_31 * 374761393i;  // City.java:56
                        iy_off_18 = iy_31 * 668265263i;  // City.java:56
                        h_124 = ix_off_12 + iy_off_18;  // City.java:56
                        h_125 = (h_124 ^ bitcast<i32>(bitcast<u32>(h_124) >> 13u)) * 1274126177i;  // City.java:57
                        v2300 = f32((h_125 ^ bitcast<i32>(bitcast<u32>(h_125) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                        v2302 = (ix_31 + 1i) * 374761393i;  // City.java:56
                        h_126 = v2302 + iy_off_18;  // City.java:56
                        h_127 = (h_126 ^ bitcast<i32>(bitcast<u32>(h_126) >> 13u)) * 1274126177i;  // City.java:57
                        v2312 = v2300 + (((f32((h_127 ^ bitcast<i32>(bitcast<u32>(h_127) >> 16u)) & 65535i) * 1.5258789e-5f) - v2300) * fx_44);  // City.java:47
                        v2314 = (iy_31 + 1i) * 668265263i;  // City.java:56
                        h_128 = ix_off_12 + v2314;  // City.java:56
                        h_129 = (h_128 ^ bitcast<i32>(bitcast<u32>(h_128) >> 13u)) * 1274126177i;  // City.java:57
                        v2321 = f32((h_129 ^ bitcast<i32>(bitcast<u32>(h_129) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                        h_130 = v2302 + v2314;  // City.java:56
                        h_131 = (h_130 ^ bitcast<i32>(bitcast<u32>(h_130) >> 13u)) * 1274126177i;  // City.java:57
                        tone = (0.78f + (0.44f * plot)) * (0.8f + (0.3f * (v2312 + (((v2321 + (((f32((h_131 ^ bitcast<i32>(bitcast<u32>(h_131) >> 16u)) & 65535i) * 1.5258789e-5f) - v2321) * fx_44)) - v2312) * fy_44))));  // City.java:678
                        r_7 = 0.3f * tone;  // City.java:679
                        g_4 = 0.15f * tone;  // City.java:680
                        b_29 = 0.105f * tone;  // City.java:681
                        max_38 = tc_fmax(0.0f, tc_fmin(1.0f, (pixel - 0.012f) / 0.033f));  // City.java:43
                        near_2 = 1.0f - ((max_38 * max_38) * (3.0f - (2.0f * max_38)));  // City.java:682
                        if ((tc_isnan(near_2) || tc_isnan(0.0f)) || (near_2 <= 0.0f)) {
                          r_8 = r_7;
                          g_5 = g_4;
                          b_30 = b_29;
                        } else {
                          row_1 = v_4 / 0.075f;  // City.java:684
                          floor_5 = floor(row_1);  // City.java:685
                          v4675 = floor_5 * 0.5f;  // City.java:685
                          along_5 = (v2269 / 0.225f) + (0.5f * (v4675 - floor(v4675)));  // City.java:685
                          v4679 = row_1 - floor_5;  // City.java:62
                          floor_6 = floor(along_5);  // City.java:62
                          v4694 = along_5 - floor_6;  // City.java:62
                          joint_1 = 1.0f - ((tc_fmax(0.0f, tc_fmin(1.0f, ((v4679 - 0.1f) / 0.12f) + 0.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, ((0.9f - v4679) / 0.12f) + 0.5f))) * (tc_fmax(0.0f, tc_fmin(1.0f, ((v4694 - 0.04f) / 0.05f) + 0.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, ((0.96f - v4694) / 0.05f) + 0.5f))));  // City.java:686
                          h_132 = (tc_f2i(floor_6) * 374761393i) + (tc_f2i(floor_5) * 668265263i);  // City.java:56
                          h_133 = (h_132 ^ bitcast<i32>(bitcast<u32>(h_132) >> 13u)) * 1274126177i;  // City.java:57
                          one_6 = 0.8f + (0.4f * (f32((h_133 ^ bitcast<i32>(bitcast<u32>(h_133) >> 16u)) & 65535i) * 1.5258789e-5f));  // City.java:687
                          v4722 = r_7 * one_6;  // City.java:688
                          v4724 = joint_1 * 0.7f;  // City.java:688
                          v4731 = g_4 * one_6;  // City.java:689
                          v4739 = b_29 * one_6;  // City.java:690
                          r_8 = r_7 + (((v4722 + ((0.22f - v4722) * v4724)) - r_7) * near_2);
                          g_5 = g_4 + (((v4731 + ((0.19f - v4731) * v4724)) - g_4) * near_2);
                          b_30 = b_29 + (((v4739 + ((0.16f - v4739) * v4724)) - b_29) * near_2);
                        }
                        color = (((tc_f2i(255.0f * sqrt(tc_fmax(0.0f, tc_fmin(1.0f, r_8)))) << 16u) | (tc_f2i(255.0f * sqrt(tc_fmax(0.0f, tc_fmin(1.0f, g_5)))) << 8u)) | tc_f2i(255.0f * sqrt(tc_fmax(0.0f, tc_fmin(1.0f, b_30))))) | v240;
                        sunny = 1.0f;
                        leanX = 0.0f;
                        leanY = 0.0f;
                        leanZ = 0.0f;
                        open_2 = 1.0f;
                      }
                      if (v2267) {
                        switch (0i) {
                        default: {
                          v2404 = 0.64f * (0.84f + (0.3f * plot));  // City.java:1221
                          if (!v4582) {
                            if (!(plan <= 0i)) {
                              v2406 = 0.85f;
                              break;
                            }
                          }
                          v2406 = 1.0f;
                        }
                        }
                        tone_1 = v2404 * v2406;
                      } else {
                        tone_1 = 1.0f;
                      }
                      v2408 = simple == 0i;  // City.java:1222
                      if (v2408) {
                        tone_2 = tone_1;
                      } else {
                        v2410 = v_4 / 0.34f;  // City.java:1223
                        row_2 = floor(v2410);  // City.java:1223
                        v2411 = v2410 - row_2;  // City.java:62
                        v2428 = row_2 * 0.5f;  // City.java:1224
                        v2432 = (u_4 / 0.8f) + (0.5f * (v2428 - floor(v2428)));  // City.java:1224
                        floor_8 = floor(v2432);  // City.java:62
                        v2434 = v2432 - floor_8;  // City.java:62
                        seam = 1.0f - ((tc_fmax(0.0f, tc_fmin(1.0f, ((v2411 - 0.04f) / 0.06f) + 0.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, ((0.96f - v2411) / 0.06f) + 0.5f))) * (tc_fmax(0.0f, tc_fmin(1.0f, ((v2434 - 0.015f) / 0.025f) + 0.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, ((0.985f - v2434) / 0.025f) + 0.5f))));  // City.java:1224
                        max_40 = tc_fmax(0.0f, tc_fmin(1.0f, (pixel - 0.03f) / 0.11f));  // City.java:43
                        h_134 = ((tc_f2i(floor_8) + 700i) * 374761393i) + ((tc_f2i(row_2) + 700i) * 668265263i);  // City.java:56
                        h_135 = (h_134 ^ bitcast<i32>(bitcast<u32>(h_134) >> 13u)) * 1274126177i;  // City.java:57
                        tone_2 = tone_1 * (1.0f - ((1.0f - ((max_40 * max_40) * (3.0f - (2.0f * max_40)))) * ((0.35f * seam) - (0.16f * ((f32((h_135 ^ bitcast<i32>(bitcast<u32>(h_135) >> 16u)) & 65535i) * 1.5258789e-5f) - 0.5f)))));  // City.java:1225
                      }
                      max_41 = tc_fmax(0.0f, tc_fmin(1.0f, (pixel - 0.006f) / 0.024f));  // City.java:43
                      v2500 = (u_4 * 47.0f) + 5000.0f;  // City.java:1227
                      v2501 = v_4 * 47.0f;  // City.java:1227
                      bx_22 = floor(v2500);  // City.java:67
                      by_22 = floor(v2501);  // City.java:68
                      fx_58 = v2500 - bx_22;  // City.java:69
                      fy_58 = v2501 - by_22;  // City.java:70
                      fx_59 = (fx_58 * fx_58) * (3.0f - (2.0f * fx_58));  // City.java:71
                      fy_59 = (fy_58 * fy_58) * (3.0f - (2.0f * fy_58));  // City.java:72
                      ix_45 = tc_f2i(bx_22);  // City.java:73
                      iy_45 = tc_f2i(by_22);  // City.java:74
                      ix_off_13 = ix_45 * 374761393i;  // City.java:56
                      iy_off_19 = iy_45 * 668265263i;  // City.java:56
                      h_136 = ix_off_13 + iy_off_19;  // City.java:56
                      h_137 = (h_136 ^ bitcast<i32>(bitcast<u32>(h_136) >> 13u)) * 1274126177i;  // City.java:57
                      v2521 = f32((h_137 ^ bitcast<i32>(bitcast<u32>(h_137) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                      v2523 = (ix_45 + 1i) * 374761393i;  // City.java:56
                      h_138 = v2523 + iy_off_19;  // City.java:56
                      h_139 = (h_138 ^ bitcast<i32>(bitcast<u32>(h_138) >> 13u)) * 1274126177i;  // City.java:57
                      v2533 = v2521 + (((f32((h_139 ^ bitcast<i32>(bitcast<u32>(h_139) >> 16u)) & 65535i) * 1.5258789e-5f) - v2521) * fx_59);  // City.java:47
                      v2535 = (iy_45 + 1i) * 668265263i;  // City.java:56
                      h_140 = ix_off_13 + v2535;  // City.java:56
                      h_141 = (h_140 ^ bitcast<i32>(bitcast<u32>(h_140) >> 13u)) * 1274126177i;  // City.java:57
                      v2542 = f32((h_141 ^ bitcast<i32>(bitcast<u32>(h_141) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                      h_142 = v2523 + v2535;  // City.java:56
                      h_143 = (h_142 ^ bitcast<i32>(bitcast<u32>(h_142) >> 13u)) * 1274126177i;  // City.java:57
                      tone_3 = tone_2 * (1.0f + (((1.0f - ((max_41 * max_41) * (3.0f - (2.0f * max_41)))) * 0.35f) * ((v2533 + (((v2542 + (((f32((h_143 ^ bitcast<i32>(bitcast<u32>(h_143) >> 16u)) & 65535i) * 1.5258789e-5f) - v2542) * fx_59)) - v2533) * fy_59)) - 0.5f)));  // City.java:1227
                      v_6 = f32((color >> 16u) & 255i) / 255.0f;  // City.java:667
                      lr = (v_6 * v_6) * tone_3;  // City.java:1228
                      v_7 = f32((color >> 8u) & 255i) / 255.0f;  // City.java:667
                      lg = (v_7 * v_7) * tone_3;  // City.java:1229
                      v_8 = f32(color & 255i) / 255.0f;  // City.java:667
                      lb = (v_8 * v_8) * tone_3;  // City.java:1230
                      if (v2408) {
                        lr_1 = lr;
                        lg_1 = lg;
                        lb_1 = lb;
                      } else {
                        if (v2161) {
                          lr_1 = lr;
                          lg_1 = lg;
                          lb_1 = lb;
                        } else {
                          lr_1 = lr + ((0.13f - lr) * 0.6f);
                          lg_1 = lg + ((0.13f - lg) * 0.6f);
                          lb_1 = lb + ((0.135f - lb) * 0.6f);
                        }
                      }
                      switch (0i) {
                      default: {
                        if (!v2200) {
                          if (v2408) {
                            pane = f32((color >> 24u) & 255i) / 255.0f;
                            break;
                          }
                        }
                        pane = 0.0f;
                      }
                      }
                      max_42 = tc_fmax(0.0f, tc_fmin(1.0f, (pixel - 0.4f) / 1.2f));  // City.java:43
                      mirror_1 = ((pane * real) * (0.06f + (0.7f * tc_pow(1.0f - facing, 3.0f)))) * (1.0f - ((max_42 * max_42) * (3.0f - (2.0f * max_42))));  // City.java:1237
                      v2602 = v_4 / max_37;  // City.java:1238
                      base_1 = f32(walls[u32(((skin_2 * 16i) + 1i))]) / 1000.0f;  // City.java:897
                      bay_2 = (f32(walls[u32((skin_2 * 16i))]) / 1000.0f) / f32(walls[u32(((skin_2 * 16i) + 5i))]);  // City.java:898
                      if ((tc_isnan(v2602) || tc_isnan(base_1)) || (v2602 >= base_1)) {
                        story = 1i + tc_f2i((v2602 - base_1) / (f32(walls[u32(((skin_2 * 16i) + 2i))]) / 1000.0f));
                      } else {
                        story = 0i;
                      }
                      h_144 = ((tc_f2i(floor(along_4 / bay_2)) + tc_f2i(plot * 9999.0f)) * 374761393i) + (story * 668265263i);  // City.java:56
                      h_145 = (h_144 ^ bitcast<i32>(bitcast<u32>(h_144) >> 13u)) * 1274126177i;  // City.java:57
                      v7370 = f32((h_145 ^ bitcast<i32>(bitcast<u32>(h_145) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                      if (story != 0i) {
                        v7373 = 0.58f;
                      } else {
                        v7373 = 0.35f;
                      }
                      if ((tc_isnan(v7370) || tc_isnan(v7373)) || (v7370 <= v7373)) {
                        v7382 = 0.0f;
                      } else {
                        v7377 = v7370 * 17.0f;  // City.java:901
                        v7382 = 0.45f + (0.55f * (v7377 - floor(v7377)));
                      }
                      shine_1 = (((pane * v7382) * night) * 0.9f) * lights;  // City.java:1238
                      wallish = 1.0f;
                      lr_3 = lr_1;
                      lg_3 = lg_1;
                      lb_2 = lb_1;
                      nx_8 = nx_5;
                      ny_9 = ny_6;
                      nz_1 = 0.0f;
                      sunny_1 = sunny;
                      leanX_1 = leanX;
                      leanY_1 = leanY;
                      leanZ_1 = leanZ;
                      open_3 = open_2;
                      mirror_2 = mirror_1;
                    }
                    switch (0i) {
                    default: {
                      if (!v4582) {
                        if (!v243) {
                          v2911 = v4443 + ((1.0f - v4443) * (wallish * 0.8f));  // City.java:47
                          v2916 = (0.035f + (0.765f * v2911)) * 0.86f;  // City.java:1273
                          v2924 = (0.026f + (0.694f * v2911)) * 0.68f;  // City.java:1274
                          v2931 = (0.02f + (0.53000003f * v2911)) * 0.52f;  // City.java:1275
                          r_11 = v2916 + ((lr_3 - v2916) * built);
                          g_7 = v2924 + ((lg_3 - v2924) * built);
                          b_45 = v2931 + ((lb_2 - v2931) * built);
                          break;
                        }
                      }
                      r_11 = lr_3;
                      g_7 = lg_3;
                      b_45 = lb_2;
                    }
                    }
                    if (kind_1 != 2i) {
                      nx_9 = nx_8;
                      ny_10 = ny_9;
                      nz_2 = nz_1;
                      sunny_2 = sunny_1;
                      leanX_2 = leanX_1;
                      leanY_2 = leanY_1;
                      leanZ_2 = leanZ_1;
                      wallish_1 = wallish;
                      open_4 = open_3;
                      mirror_3 = mirror_2;
                      r_12 = r_11;
                      g_8 = g_7;
                      b_46 = b_45;
                      shine_2 = shine_1;
                    } else {
                      red = view[31u] * v246;  // City.java:1282
                      nx_9 = nx_8;
                      ny_10 = ny_9;
                      nz_2 = nz_1;
                      sunny_2 = sunny_1;
                      leanX_2 = leanX_1;
                      leanY_2 = leanY_1;
                      leanZ_2 = leanZ_1;
                      wallish_1 = wallish;
                      open_4 = open_3;
                      mirror_3 = mirror_2;
                      r_12 = r_11 + (((0.6f + ((-0.08000004f) * wallish)) - r_11) * red);
                      g_8 = g_7 + (((0.155f + ((-0.04f) * wallish)) - g_7) * red);
                      b_46 = b_45 + (((0.085f + ((-0.025000002f) * wallish)) - b_45) * red);
                      shine_2 = shine_1;
                    }
                  } else {
                    v2029 = tc_f2i(x_6 * 2.2f);  // City.java:1147
                    h_118 = ((v2029 + 9000i) * 374761393i) + ((tc_f2i(y_6 * 2.2f) + 9000i) * 668265263i);  // City.java:56
                    h_119 = (h_118 ^ bitcast<i32>(bitcast<u32>(h_118) >> 13u)) * 1274126177i;  // City.java:57
                    v2048 = f32((h_119 ^ bitcast<i32>(bitcast<u32>(h_119) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                    r_12 = 0.13f + (0.07f * v2048);  // City.java:1148
                    g_8 = 0.15f + (0.08f * v2048);  // City.java:1149
                    h_120 = ((v2029 + 77i) * 374761393i) + (tc_f2i(z_6 * 2.2f) * 668265263i);  // City.java:56
                    h_121 = (h_120 ^ bitcast<i32>(bitcast<u32>(h_120) >> 13u)) * 1274126177i;  // City.java:57
                    nx_9 = v234 + (0.4f * ((f32((h_121 ^ bitcast<i32>(bitcast<u32>(h_121) >> 16u)) & 65535i) * 1.5258789e-5f) - 0.5f));  // City.java:1151
                    ny_10 = ny;
                    nz_2 = 0.75f;
                    sunny_2 = 1.0f;
                    leanX_2 = 0.0f;
                    leanY_2 = 0.0f;
                    leanZ_2 = 0.0f;
                    wallish_1 = 0.0f;
                    open_4 = 1.0f;
                    mirror_3 = 0.0f;
                    b_46 = 0.065f;
                    shine_2 = 0.0f;
                  }
                } else {
                  e = tc_fmax(0.7f, pixel);  // City.java:1082
                  gx_17 = tc_fmax(0.0f, tc_fmin(2998.99f, (v4386 - e) - 0.5f));  // City.java:174
                  ix_22 = tc_f2i(gx_17);  // City.java:176
                  fx_27 = gx_17 - f32(ix_22);  // City.java:178
                  at_28 = iy_off_8 + ix_22;  // City.java:180
                  v1083 = 1.0f - fx_27;  // City.java:181
                  gx_18 = tc_fmax(0.0f, tc_fmin(2998.99f, (v4386 + e) - 0.5f));  // City.java:174
                  ix_23 = tc_f2i(gx_18);  // City.java:176
                  fx_28 = gx_18 - f32(ix_23);  // City.java:178
                  at_29 = iy_off_8 + ix_23;  // City.java:180
                  v1108 = 1.0f - fx_28;  // City.java:181
                  v1128 = 2.0f * e;  // City.java:1083
                  nx_1 = (((((ground[u32(at_28)] * v1083) + (ground[u32((at_28 + 1i))] * fx_27)) * v725) + (((ground[u32((at_28 + 3000i))] * v1083) + (ground[u32(((at_28 + 3000i) + 1i))] * fx_27)) * fy_20)) - ((((ground[u32(at_29)] * v1108) + (ground[u32((at_29 + 1i))] * fx_28)) * v725) + (((ground[u32((at_29 + 3000i))] * v1108) + (ground[u32(((at_29 + 3000i) + 1i))] * fx_28)) * fy_20))) / v1128;  // City.java:1083
                  gy_17 = tc_fmax(0.0f, tc_fmin(2998.99f, (v7290 + e) - 0.5f));  // City.java:175
                  iy_22 = tc_f2i(gy_17);  // City.java:177
                  fy_27 = gy_17 - f32(iy_22);  // City.java:179
                  at_30 = (iy_22 * 3000i) + ix_16;  // City.java:180
                  gy_18 = tc_fmax(0.0f, tc_fmin(2998.99f, (v7290 - e) - 0.5f));  // City.java:175
                  iy_23 = tc_f2i(gy_18);  // City.java:177
                  fy_28 = gy_18 - f32(iy_23);  // City.java:179
                  at_31 = (iy_23 * 3000i) + ix_16;  // City.java:180
                  ny_2 = (((((ground[u32(at_30)] * v718) + (ground[u32((at_30 + 1i))] * fx_20)) * (1.0f - fy_27)) + (((ground[u32((at_30 + 3000i))] * v718) + (ground[u32(((at_30 + 3000i) + 1i))] * fx_20)) * fy_27)) - ((((ground[u32(at_31)] * v718) + (ground[u32((at_31 + 1i))] * fx_20)) * (1.0f - fy_28)) + (((ground[u32((at_31 + 3000i))] * v718) + (ground[u32(((at_31 + 3000i) + 1i))] * fx_20)) * fy_28))) / v1128;  // City.java:1084
                  one_4 = inverseSqrt((1.0f + (nx_1 * nx_1)) + (ny_2 * ny_2));  // City.java:1085
                  nx_2 = nx_1 * one_4;  // City.java:1086
                  ny_3 = ny_2 * one_4;  // City.java:1087
                  v1188 = x_6 * 1.7f;  // City.java:1089
                  v1190 = v1188 + 5000.0f;  // City.java:1089
                  v1191 = y_6 * 1.7f;  // City.java:1089
                  v1192 = v1191 + 5000.0f;  // City.java:1089
                  bx_13 = floor(v1190);  // City.java:67
                  by_13 = floor(v1192);  // City.java:68
                  fx_29 = v1190 - bx_13;  // City.java:69
                  fy_29 = v1192 - by_13;  // City.java:70
                  fx_30 = (fx_29 * fx_29) * (3.0f - (2.0f * fx_29));  // City.java:71
                  fy_30 = (fy_29 * fy_29) * (3.0f - (2.0f * fy_29));  // City.java:72
                  ix_24 = tc_f2i(bx_13);  // City.java:73
                  iy_24 = tc_f2i(by_13);  // City.java:74
                  ix_off_5 = ix_24 * 374761393i;  // City.java:56
                  iy_off_11 = iy_24 * 668265263i;  // City.java:56
                  h_56 = ix_off_5 + iy_off_11;  // City.java:56
                  h_57 = (h_56 ^ bitcast<i32>(bitcast<u32>(h_56) >> 13u)) * 1274126177i;  // City.java:57
                  v1213 = f32((h_57 ^ bitcast<i32>(bitcast<u32>(h_57) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                  v1215 = (ix_24 + 1i) * 374761393i;  // City.java:56
                  h_58 = v1215 + iy_off_11;  // City.java:56
                  h_59 = (h_58 ^ bitcast<i32>(bitcast<u32>(h_58) >> 13u)) * 1274126177i;  // City.java:57
                  v1225 = v1213 + (((f32((h_59 ^ bitcast<i32>(bitcast<u32>(h_59) >> 16u)) & 65535i) * 1.5258789e-5f) - v1213) * fx_30);  // City.java:47
                  v1227 = (iy_24 + 1i) * 668265263i;  // City.java:56
                  h_60 = ix_off_5 + v1227;  // City.java:56
                  h_61 = (h_60 ^ bitcast<i32>(bitcast<u32>(h_60) >> 13u)) * 1274126177i;  // City.java:57
                  v1234 = f32((h_61 ^ bitcast<i32>(bitcast<u32>(h_61) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                  h_62 = v1215 + v1227;  // City.java:56
                  h_63 = (h_62 ^ bitcast<i32>(bitcast<u32>(h_62) >> 13u)) * 1274126177i;  // City.java:57
                  grain_1 = 0.85f + (0.3f * (v1225 + (((v1234 + (((f32((h_63 ^ bitcast<i32>(bitcast<u32>(h_63) >> 16u)) & 65535i) * 1.5258789e-5f) - v1234) * fx_30)) - v1225) * fy_30)));  // City.java:1089
                  max_20 = tc_fmax(0.0f, tc_fmin(1.0f, (pixel - 0.01f) / 0.04f));  // City.java:43
                  fine = 1.0f - ((max_20 * max_20) * (3.0f - (2.0f * max_20)));  // City.java:1090
                  max_21 = tc_fmax(0.0f, tc_fmin(1.0f, ((v4526 - v4480) - 0.03f) / 0.060000002f));  // City.java:43
                  max_22 = tc_fmax(0.0f, tc_fmin(1.0f, ((v4505 - v4526) - 0.02f) / 0.05f));  // City.java:43
                  max_23 = tc_fmax(0.0f, tc_fmin(1.0f, ((v4505 - v4480) - 0.02f) / 0.030000001f));  // City.java:43
                  green = ((max_22 * max_22) * (3.0f - (2.0f * max_22))) * ((max_23 * max_23) * (3.0f - (2.0f * max_23)));  // City.java:1092
                  at_32 = (108000000i + iy_off_9) + ix_17;  // City.java:206
                  a_26 = (f32((photo[u32(at_32)] >> 24u) & 255i) * v795) + (f32((photo[u32((at_32 + 1i))] >> 24u) & 255i) * fx_21);  // City.java:207
                  b_26 = (f32((photo[u32((at_32 + 6000i))] >> 24u) & 255i) * v795) + (f32((photo[u32(((at_32 + 6000i) + 1i))] >> 24u) & 255i) * fx_21);  // City.java:208
                  road = 0.25f * ((((a_26 * v796) + (b_26 * fy_21)) - 128.0f) * 0.0625f);  // City.java:1093
                  curb = tc_fmax(0.04f, pixel);  // City.java:1094
                  v1326 = road / curb;  // City.java:1096
                  max_24 = tc_fmax(0.0f, tc_fmin(1.0f, 0.5f - v1326));  // City.java:43
                  v1331 = x_6 + 5000.0f;  // City.java:1097
                  v1332 = v1331 / 0.6f;  // City.java:1097
                  v1334 = v1332 - floor(v1332);  // City.java:62
                  v1347 = y_6 + 5000.0f;  // City.java:1097
                  v1348 = v1347 / 0.6f;  // City.java:1097
                  v1350 = v1348 - floor(v1348);  // City.java:62
                  slab = 1.0f - ((fine * 0.35f) * (1.0f - ((tc_fmax(0.0f, tc_fmin(1.0f, ((v1334 - 0.03f) / 0.05f) + 0.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, ((0.97f - v1334) / 0.05f) + 0.5f))) * (tc_fmax(0.0f, tc_fmin(1.0f, ((v1350 - 0.03f) / 0.05f) + 0.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, ((0.97f - v1350) / 0.05f) + 0.5f))))));  // City.java:1097
                  h_64 = (tc_f2i(v1332) * 374761393i) + (tc_f2i(v1348) * 668265263i);  // City.java:56
                  h_65 = (h_64 ^ bitcast<i32>(bitcast<u32>(h_64) >> 13u)) * 1274126177i;  // City.java:57
                  stone = ((0.3f * slab) * grain_1) * (0.9f + ((0.2f * (f32((h_65 ^ bitcast<i32>(bitcast<u32>(h_65) >> 16u)) & 65535i) * 1.5258789e-5f)) * fine));  // City.java:1098
                  v1387 = stone + (((v4480 * 0.55f) - stone) * 0.25f);  // City.java:47
                  v1388 = stone * 0.97f;  // City.java:1100
                  v1392 = v1388 + (((v4505 * 0.55f) - v1388) * 0.25f);  // City.java:47
                  v1393 = stone * 0.9f;  // City.java:1101
                  v1397 = v1393 + (((v4526 * 0.55f) - v1393) * 0.25f);  // City.java:47
                  h_66 = (tc_f2i(v1331 * 40.0f) * 374761393i) + (tc_f2i(v1347 * 40.0f) * 668265263i);  // City.java:56
                  h_67 = (h_66 ^ bitcast<i32>(bitcast<u32>(h_66) >> 13u)) * 1274126177i;  // City.java:57
                  tar = (0.085f * grain_1) * (1.0f + ((0.5f * fine) * ((f32((h_67 ^ bitcast<i32>(bitcast<u32>(h_67) >> 16u)) & 65535i) * 1.5258789e-5f) - 0.5f)));  // City.java:1102
                  v1420 = v1387 + ((tar - v1387) * max_24);  // City.java:47
                  v1423 = v1392 + ((tar - v1392) * max_24);  // City.java:47
                  v1428 = v1397 + (((tar * 1.05f) - v1397) * max_24);  // City.java:47
                  max_25 = tc_fmax(0.0f, tc_fmin(1.0f, (pixel - 0.05f) / 0.15f));  // City.java:43
                  line = tc_fmax(tc_fmax(0.0f, tc_fmin(1.0f, ((road - (-0.38f)) / curb) + 0.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, (((-0.28f) - road) / curb) + 0.5f)), tc_fmax(0.0f, tc_fmin(1.0f, ((road - (-0.62f)) / curb) + 0.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, (((-0.52f) - road) / curb) + 0.5f))) * (1.0f - ((max_25 * max_25) * (3.0f - (2.0f * max_25))));  // City.java:1106
                  v1467 = line * 0.8f;  // City.java:1107
                  v1470 = v1420 + ((0.55f - v1420) * v1467);  // City.java:47
                  v1474 = v1423 + ((0.4f - v1423) * v1467);  // City.java:47
                  v1477 = v1428 + ((0.05f - v1428) * v1467);  // City.java:47
                  v1486 = tc_fmax(0.0f, tc_fmin(1.0f, v1326 + 0.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, ((0.16f - road) / curb) + 0.5f));  // City.java:673
                  v1490 = v1470 + ((0.36f - v1470) * v1486);  // City.java:47
                  v1493 = v1474 + ((0.35f - v1474) * v1486);  // City.java:47
                  v1497 = v1477 + ((0.32f - v1477) * v1486);  // City.java:47
                  v1500 = (x_6 * 6.0f) + 9000.0f;  // City.java:1114
                  v1502 = (y_6 * 6.0f) + 9000.0f;  // City.java:1114
                  bx_14 = floor(v1500);  // City.java:67
                  by_14 = floor(v1502);  // City.java:68
                  fx_31 = v1500 - bx_14;  // City.java:69
                  fy_31 = v1502 - by_14;  // City.java:70
                  fx_32 = (fx_31 * fx_31) * (3.0f - (2.0f * fx_31));  // City.java:71
                  fy_32 = (fy_31 * fy_31) * (3.0f - (2.0f * fy_31));  // City.java:72
                  ix_25 = tc_f2i(bx_14);  // City.java:73
                  iy_25 = tc_f2i(by_14);  // City.java:74
                  ix_off_6 = ix_25 * 374761393i;  // City.java:56
                  iy_off_12 = iy_25 * 668265263i;  // City.java:56
                  h_68 = ix_off_6 + iy_off_12;  // City.java:56
                  h_69 = (h_68 ^ bitcast<i32>(bitcast<u32>(h_68) >> 13u)) * 1274126177i;  // City.java:57
                  v1517 = f32((h_69 ^ bitcast<i32>(bitcast<u32>(h_69) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                  v1519 = (ix_25 + 1i) * 374761393i;  // City.java:56
                  h_70 = v1519 + iy_off_12;  // City.java:56
                  h_71 = (h_70 ^ bitcast<i32>(bitcast<u32>(h_70) >> 13u)) * 1274126177i;  // City.java:57
                  v1529 = v1517 + (((f32((h_71 ^ bitcast<i32>(bitcast<u32>(h_71) >> 16u)) & 65535i) * 1.5258789e-5f) - v1517) * fx_32);  // City.java:47
                  v1531 = (iy_25 + 1i) * 668265263i;  // City.java:56
                  h_72 = ix_off_6 + v1531;  // City.java:56
                  h_73 = (h_72 ^ bitcast<i32>(bitcast<u32>(h_72) >> 13u)) * 1274126177i;  // City.java:57
                  v1538 = f32((h_73 ^ bitcast<i32>(bitcast<u32>(h_73) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                  h_74 = v1519 + v1531;  // City.java:56
                  h_75 = (h_74 ^ bitcast<i32>(bitcast<u32>(h_74) >> 13u)) * 1274126177i;  // City.java:57
                  grass = (0.7f + (0.6f * (v1529 + (((v1538 + (((f32((h_75 ^ bitcast<i32>(bitcast<u32>(h_75) >> 16u)) & 65535i) * 1.5258789e-5f) - v1538) * fx_32)) - v1529) * fy_32)))) * grain_1;  // City.java:1114
                  v1568 = v1347 / 0.13f;  // City.java:1119
                  row = floor(v1568);  // City.java:1119
                  v1571 = row * 0.5f;  // City.java:1120
                  sett = (v1331 / 0.21f) + (0.5f * (v1571 - floor(v1571)));  // City.java:1120
                  v1576 = sett - floor(sett);  // City.java:62
                  v1591 = v1568 - row;  // City.java:62
                  joint = (tc_fmax(0.0f, tc_fmin(1.0f, ((v1576 - 0.07f) / 0.1f) + 0.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, ((0.93f - v1576) / 0.1f) + 0.5f))) * (tc_fmax(0.0f, tc_fmin(1.0f, ((v1591 - 0.1f) / 0.14f) + 0.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, ((0.9f - v1591) / 0.14f) + 0.5f)));  // City.java:1121
                  h_76 = (tc_f2i(sett) * 374761393i) + (tc_f2i(row) * 668265263i);  // City.java:56
                  h_77 = (h_76 ^ bitcast<i32>(bitcast<u32>(h_76) >> 13u)) * 1274126177i;  // City.java:57
                  mud = ((0.25f * grain_1) * (1.0f + ((((0.45f + (0.55f * joint)) * (0.8f + (0.4f * (f32((h_77 ^ bitcast<i32>(bitcast<u32>(h_77) >> 16u)) & 65535i) * 1.5258789e-5f)))) - 1.0f) * fine))) * (0.45f + (0.55f * v4443));  // City.java:1123
                  v1629 = 0.035f + (0.765f * v4443);  // City.java:47
                  v1633 = 0.026f + (0.694f * v4443);  // City.java:47
                  v1636 = 0.02f + (0.53000003f * v4443);  // City.java:47
                  v1640 = v1629 + (((mud * 1.05f) - v1629) * built);  // City.java:47
                  v1645 = v1633 + (((mud * 0.96f) - v1633) * built);  // City.java:47
                  v1650 = v1636 + (((mud * 0.82f) - v1636) * built);  // City.java:47
                  wet = ((max_21 * max_21) * (3.0f - (2.0f * max_21))) * tc_fmax(now_10, built);  // City.java:1130
                  v1654 = v1640 + (((v1490 + (((0.085f * grass) - v1490) * green)) - v1640) * now_10);  // City.java:47
                  v1661 = v1645 + (((v1493 + (((0.135f * grass) - v1493) * green)) - v1645) * now_10);  // City.java:47
                  v1667 = v1650 + (((v1497 + (((0.035f * grass) - v1497) * green)) - v1650) * now_10);  // City.java:47
                  v1675 = (x_6 * 0.23f) + 700.0f;  // City.java:1134
                  v1677 = (y_6 * 0.23f) + 700.0f;  // City.java:1134
                  bx_15 = floor(v1675);  // City.java:67
                  by_15 = floor(v1677);  // City.java:68
                  fx_33 = v1675 - bx_15;  // City.java:69
                  fy_33 = v1677 - by_15;  // City.java:70
                  fx_34 = (fx_33 * fx_33) * (3.0f - (2.0f * fx_33));  // City.java:71
                  fy_34 = (fy_33 * fy_33) * (3.0f - (2.0f * fy_33));  // City.java:72
                  ix_26 = tc_f2i(bx_15);  // City.java:73
                  iy_26 = tc_f2i(by_15);  // City.java:74
                  ix_off_7 = ix_26 * 374761393i;  // City.java:56
                  iy_off_13 = iy_26 * 668265263i;  // City.java:56
                  h_78 = ix_off_7 + iy_off_13;  // City.java:56
                  h_79 = (h_78 ^ bitcast<i32>(bitcast<u32>(h_78) >> 13u)) * 1274126177i;  // City.java:57
                  v1692 = f32((h_79 ^ bitcast<i32>(bitcast<u32>(h_79) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                  v1694 = (ix_26 + 1i) * 374761393i;  // City.java:56
                  h_80 = v1694 + iy_off_13;  // City.java:56
                  h_81 = (h_80 ^ bitcast<i32>(bitcast<u32>(h_80) >> 13u)) * 1274126177i;  // City.java:57
                  v1704 = v1692 + (((f32((h_81 ^ bitcast<i32>(bitcast<u32>(h_81) >> 16u)) & 65535i) * 1.5258789e-5f) - v1692) * fx_34);  // City.java:47
                  v1706 = (iy_26 + 1i) * 668265263i;  // City.java:56
                  h_82 = ix_off_7 + v1706;  // City.java:56
                  h_83 = (h_82 ^ bitcast<i32>(bitcast<u32>(h_82) >> 13u)) * 1274126177i;  // City.java:57
                  v1713 = f32((h_83 ^ bitcast<i32>(bitcast<u32>(h_83) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                  h_84 = v1694 + v1706;  // City.java:56
                  h_85 = (h_84 ^ bitcast<i32>(bitcast<u32>(h_84) >> 13u)) * 1274126177i;  // City.java:57
                  max_26 = tc_fmax(0.0f, tc_fmin(1.0f, ((v1704 + (((v1713 + (((f32((h_85 ^ bitcast<i32>(bitcast<u32>(h_85) >> 16u)) & 65535i) * 1.5258789e-5f) - v1713) * fx_34)) - v1704) * fy_34)) - 0.45f) / 0.3f));  // City.java:43
                  v1735 = 1.0f - green;  // City.java:1134
                  puddle = ((max_26 * max_26) * (3.0f - (2.0f * max_26))) * v1735;  // City.java:1134
                  v1736 = 1.0f - wet;  // City.java:1135
                  max_27 = tc_fmax(0.0f, tc_fmin(1.0f, (v696 - 60.0f) / 80.0f));  // City.java:43
                  v1755 = (x_6 * 0.31f) + 900.0f;  // City.java:1135
                  v1757 = (y_6 * 0.31f) + 900.0f;  // City.java:1135
                  bx_16 = floor(v1755);  // City.java:67
                  by_16 = floor(v1757);  // City.java:68
                  fx_35 = v1755 - bx_16;  // City.java:69
                  fy_35 = v1757 - by_16;  // City.java:70
                  fx_36 = (fx_35 * fx_35) * (3.0f - (2.0f * fx_35));  // City.java:71
                  fy_36 = (fy_35 * fy_35) * (3.0f - (2.0f * fy_35));  // City.java:72
                  ix_27 = tc_f2i(bx_16);  // City.java:73
                  iy_27 = tc_f2i(by_16);  // City.java:74
                  ix_off_8 = ix_27 * 374761393i;  // City.java:56
                  iy_off_14 = iy_27 * 668265263i;  // City.java:56
                  h_86 = ix_off_8 + iy_off_14;  // City.java:56
                  h_87 = (h_86 ^ bitcast<i32>(bitcast<u32>(h_86) >> 13u)) * 1274126177i;  // City.java:57
                  v1772 = f32((h_87 ^ bitcast<i32>(bitcast<u32>(h_87) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                  v1774 = (ix_27 + 1i) * 374761393i;  // City.java:56
                  h_88 = v1774 + iy_off_14;  // City.java:56
                  h_89 = (h_88 ^ bitcast<i32>(bitcast<u32>(h_88) >> 13u)) * 1274126177i;  // City.java:57
                  v1784 = v1772 + (((f32((h_89 ^ bitcast<i32>(bitcast<u32>(h_89) >> 16u)) & 65535i) * 1.5258789e-5f) - v1772) * fx_36);  // City.java:47
                  v1786 = (iy_27 + 1i) * 668265263i;  // City.java:56
                  h_90 = ix_off_8 + v1786;  // City.java:56
                  h_91 = (h_90 ^ bitcast<i32>(bitcast<u32>(h_90) >> 13u)) * 1274126177i;  // City.java:57
                  v1793 = f32((h_91 ^ bitcast<i32>(bitcast<u32>(h_91) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                  h_92 = v1774 + v1786;  // City.java:56
                  h_93 = (h_92 ^ bitcast<i32>(bitcast<u32>(h_92) >> 13u)) * 1274126177i;  // City.java:57
                  v1808 = v1188 + 900.0f;  // City.java:1135
                  v1809 = v1191 + 900.0f;  // City.java:1135
                  bx_17 = floor(v1808);  // City.java:67
                  by_17 = floor(v1809);  // City.java:68
                  fx_37 = v1808 - bx_17;  // City.java:69
                  fy_37 = v1809 - by_17;  // City.java:70
                  fx_38 = (fx_37 * fx_37) * (3.0f - (2.0f * fx_37));  // City.java:71
                  fy_38 = (fy_37 * fy_37) * (3.0f - (2.0f * fy_37));  // City.java:72
                  ix_28 = tc_f2i(bx_17);  // City.java:73
                  iy_28 = tc_f2i(by_17);  // City.java:74
                  ix_off_9 = ix_28 * 374761393i;  // City.java:56
                  iy_off_15 = iy_28 * 668265263i;  // City.java:56
                  h_94 = ix_off_9 + iy_off_15;  // City.java:56
                  h_95 = (h_94 ^ bitcast<i32>(bitcast<u32>(h_94) >> 13u)) * 1274126177i;  // City.java:57
                  v1824 = f32((h_95 ^ bitcast<i32>(bitcast<u32>(h_95) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                  v1826 = (ix_28 + 1i) * 374761393i;  // City.java:56
                  h_96 = v1826 + iy_off_15;  // City.java:56
                  h_97 = (h_96 ^ bitcast<i32>(bitcast<u32>(h_96) >> 13u)) * 1274126177i;  // City.java:57
                  v1836 = v1824 + (((f32((h_97 ^ bitcast<i32>(bitcast<u32>(h_97) >> 16u)) & 65535i) * 1.5258789e-5f) - v1824) * fx_38);  // City.java:47
                  v1838 = (iy_28 + 1i) * 668265263i;  // City.java:56
                  h_98 = ix_off_9 + v1838;  // City.java:56
                  h_99 = (h_98 ^ bitcast<i32>(bitcast<u32>(h_98) >> 13u)) * 1274126177i;  // City.java:57
                  v1845 = f32((h_99 ^ bitcast<i32>(bitcast<u32>(h_99) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                  h_100 = v1826 + v1838;  // City.java:56
                  h_101 = (h_100 ^ bitcast<i32>(bitcast<u32>(h_100) >> 13u)) * 1274126177i;  // City.java:57
                  max_28 = tc_fmax(0.0f, tc_fmin(1.0f, (((0.7f * (v1784 + (((v1793 + (((f32((h_93 ^ bitcast<i32>(bitcast<u32>(h_93) >> 16u)) & 65535i) * 1.5258789e-5f) - v1793) * fx_36)) - v1784) * fy_36))) + (0.3f * (v1836 + (((v1845 + (((f32((h_101 ^ bitcast<i32>(bitcast<u32>(h_101) >> 16u)) & 65535i) * 1.5258789e-5f) - v1845) * fx_38)) - v1836) * fy_38)))) - 0.68f) / 0.07999998f));  // City.java:43
                  damp = ((((v1735 * v1736) * real) * v233) * (1.0f - ((max_27 * max_27) * (3.0f - (2.0f * max_27))))) * ((max_28 * max_28) * (3.0f - (2.0f * max_28)));  // City.java:1135
                  v1871 = 1.0f - (0.45f * damp);  // City.java:1136
                  r_5 = (v1654 + ((0.025f - v1654) * wet)) * v1871;  // City.java:1136
                  g_3 = (v1661 + ((0.04f - v1661) * wet)) * v1871;  // City.java:1137
                  b_27 = (v1667 + ((0.042f - v1667) * wet)) * (1.0f - (0.42f * damp));  // City.java:1138
                  mirror = ((wet * 0.75f) + (((v1736 * real) * night) * (0.12f + (0.45f * puddle)))) + (damp * (0.04f + (0.6f * tc_pow(1.0f - abs(dz_2), 4.0f))));  // City.java:1139
                  if ((tc_isnan(wet) || tc_isnan(0.3f)) || (wet <= 0.3f)) {
                    nx_3 = nx_2;
                    ny_4 = ny_3;
                    nz = one_4;
                  } else {
                    v1891 = x_6 * 1.1f;  // City.java:1141
                    v1893 = y_6 * 2.3f;  // City.java:1141
                    bx_18 = floor(v1891);  // City.java:67
                    by_18 = floor(v1893);  // City.java:68
                    fx_39 = v1891 - bx_18;  // City.java:69
                    fy_39 = v1893 - by_18;  // City.java:70
                    fx_40 = (fx_39 * fx_39) * (3.0f - (2.0f * fx_39));  // City.java:71
                    fy_40 = (fy_39 * fy_39) * (3.0f - (2.0f * fy_39));  // City.java:72
                    ix_29 = tc_f2i(bx_18);  // City.java:73
                    iy_29 = tc_f2i(by_18);  // City.java:74
                    ix_off_10 = ix_29 * 374761393i;  // City.java:56
                    iy_off_16 = iy_29 * 668265263i;  // City.java:56
                    h_102 = ix_off_10 + iy_off_16;  // City.java:56
                    h_103 = (h_102 ^ bitcast<i32>(bitcast<u32>(h_102) >> 13u)) * 1274126177i;  // City.java:57
                    v1908 = f32((h_103 ^ bitcast<i32>(bitcast<u32>(h_103) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                    v1910 = (ix_29 + 1i) * 374761393i;  // City.java:56
                    h_104 = v1910 + iy_off_16;  // City.java:56
                    h_105 = (h_104 ^ bitcast<i32>(bitcast<u32>(h_104) >> 13u)) * 1274126177i;  // City.java:57
                    v1920 = v1908 + (((f32((h_105 ^ bitcast<i32>(bitcast<u32>(h_105) >> 16u)) & 65535i) * 1.5258789e-5f) - v1908) * fx_40);  // City.java:47
                    v1922 = (iy_29 + 1i) * 668265263i;  // City.java:56
                    h_106 = ix_off_10 + v1922;  // City.java:56
                    h_107 = (h_106 ^ bitcast<i32>(bitcast<u32>(h_106) >> 13u)) * 1274126177i;  // City.java:57
                    v1929 = f32((h_107 ^ bitcast<i32>(bitcast<u32>(h_107) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                    h_108 = v1910 + v1922;  // City.java:56
                    h_109 = (h_108 ^ bitcast<i32>(bitcast<u32>(h_108) >> 13u)) * 1274126177i;  // City.java:57
                    nx_3 = 0.02f * ((v1920 + (((v1929 + (((f32((h_109 ^ bitcast<i32>(bitcast<u32>(h_109) >> 16u)) & 65535i) * 1.5258789e-5f) - v1929) * fx_40)) - v1920) * fy_40)) - 0.5f);  // City.java:1141
                    v1946 = (x_6 * 2.1f) + 40.0f;  // City.java:1142
                    v1948 = y_6 * 1.3f;  // City.java:1142
                    bx_19 = floor(v1946);  // City.java:67
                    by_19 = floor(v1948);  // City.java:68
                    fx_41 = v1946 - bx_19;  // City.java:69
                    fy_41 = v1948 - by_19;  // City.java:70
                    fx_42 = (fx_41 * fx_41) * (3.0f - (2.0f * fx_41));  // City.java:71
                    fy_42 = (fy_41 * fy_41) * (3.0f - (2.0f * fy_41));  // City.java:72
                    ix_30 = tc_f2i(bx_19);  // City.java:73
                    iy_30 = tc_f2i(by_19);  // City.java:74
                    ix_off_11 = ix_30 * 374761393i;  // City.java:56
                    iy_off_17 = iy_30 * 668265263i;  // City.java:56
                    h_110 = ix_off_11 + iy_off_17;  // City.java:56
                    h_111 = (h_110 ^ bitcast<i32>(bitcast<u32>(h_110) >> 13u)) * 1274126177i;  // City.java:57
                    v1963 = f32((h_111 ^ bitcast<i32>(bitcast<u32>(h_111) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                    v1965 = (ix_30 + 1i) * 374761393i;  // City.java:56
                    h_112 = v1965 + iy_off_17;  // City.java:56
                    h_113 = (h_112 ^ bitcast<i32>(bitcast<u32>(h_112) >> 13u)) * 1274126177i;  // City.java:57
                    v1975 = v1963 + (((f32((h_113 ^ bitcast<i32>(bitcast<u32>(h_113) >> 16u)) & 65535i) * 1.5258789e-5f) - v1963) * fx_42);  // City.java:47
                    v1977 = (iy_30 + 1i) * 668265263i;  // City.java:56
                    h_114 = ix_off_11 + v1977;  // City.java:56
                    h_115 = (h_114 ^ bitcast<i32>(bitcast<u32>(h_114) >> 13u)) * 1274126177i;  // City.java:57
                    v1984 = f32((h_115 ^ bitcast<i32>(bitcast<u32>(h_115) >> 16u)) & 65535i) * 1.5258789e-5f;  // City.java:58
                    h_116 = v1965 + v1977;  // City.java:56
                    h_117 = (h_116 ^ bitcast<i32>(bitcast<u32>(h_116) >> 13u)) * 1274126177i;  // City.java:57
                    ny_4 = 0.02f * ((v1975 + (((v1984 + (((f32((h_117 ^ bitcast<i32>(bitcast<u32>(h_117) >> 16u)) & 65535i) * 1.5258789e-5f) - v1984) * fx_42)) - v1975) * fy_42)) - 0.5f);  // City.java:1142
                    nz = 1.0f;
                  }
                  a_27 = (f32(photo[u32(at_32)] & 255i) * v795) + (f32(photo[u32((at_32 + 1i))] & 255i) * fx_21);  // City.java:207
                  b_28 = (f32(photo[u32((at_32 + 6000i))] & 255i) * v795) + (f32(photo[u32(((at_32 + 6000i) + 1i))] & 255i) * fx_21);  // City.java:208
                  shine_2 = ((v231 * real) * 0.05f) * tc_fmax(0.0f, tc_fmin(1.0f, 1.2f - (0.12f * ((((a_27 * v796) + (b_28 * fy_21)) - 128.0f) * 0.0625f))));  // City.java:1145
                  nx_9 = nx_3;
                  ny_10 = ny_4;
                  nz_2 = nz;
                  sunny_2 = 1.0f;
                  leanX_2 = 0.0f;
                  leanY_2 = 0.0f;
                  leanZ_2 = 0.0f;
                  wallish_1 = 0.0f;
                  open_4 = 1.0f;
                  mirror_3 = mirror;
                  r_12 = r_5;
                  g_8 = g_3;
                  b_46 = b_27;
                }
              }
              }
              nx_14 = nx_9;
              ny_15 = ny_10;
              nz_5 = nz_2;
              sunny_3 = sunny_2;
              leanX_3 = leanX_2;
              leanY_3 = leanY_2;
              leanZ_3 = leanZ_2;
              kind_2 = kind_1;
              wallish_2 = wallish_1;
              floor_10 = v737;
              now_12 = now_10;
              open_5 = open_4;
              real_1 = real;
              mirror_4 = mirror_3;
              r_13 = r_12;
              g_9 = g_8;
              b_51 = b_46;
              shine_3 = shine_2;
            }
            sun_7 = tc_fmax(0.0f, ((nx_14 * lx) + (ny_15 * ly)) + (nz_5 * lz));  // City.java:1321
            if ((tc_isnan(sun_7) || tc_isnan(0.0f)) || (sun_7 <= 0.0f)) {
              sun_8 = sun_7;
            } else {
              sun_8 = (sunny_3 * tc_fmax(0.0f, ((sun_7 + (leanX_3 * lx)) + (leanY_3 * ly)) + (leanZ_3 * lz))) / sqrt(((1.0f + (leanX_3 * leanX_3)) + (leanY_3 * leanY_3)) + (leanZ_3 * leanZ_3));  // City.java:1323
            }
            if (v697) {
              sun_9 = sun_8;
            } else {
              if ((tc_isnan(sun_8) || tc_isnan(0.0f)) || (sun_8 <= 0.0f)) {
                sun_9 = sun_8;
              } else {
                if (v242) {
                  sun_9 = sun_8;
                } else {
                  lift = 0.08f + (8.0e-4f * v696);  // City.java:1326
                  v3129 = x_6 + (nx_14 * lift);  // City.java:1327
                  v3131 = y_6 + (ny_15 * lift);  // City.java:1327
                  v3134 = (z_6 + (nz_5 * lift)) + 0.02f;  // City.java:1327
                  v3137 = k0_2 < 0i;  // City.java:514
                  if (v3137) {
                    if (v154) {
                      world_2 = 1i;
                    } else {
                      world_2 = 0i;
                    }
                  } else {
                    world_2 = 2i;
                  }
                  cells_2 = world_2 * 9000000i;  // City.java:515
                  smalls_2 = 27000000i + ((world_2 * 375i) * 375i);  // City.java:516
                  bigs_2 = 27421875i + ((world_2 * 47i) * 47i);  // City.java:517
                  if (v3137) {
                    here_2 = 0i;
                  } else {
                    here_2 = 9000000i;
                  }
                  if (v3137) {
                    reach_2 = view[u32((t0 + 6i))];
                  } else {
                    reach_2 = view[u32((t0 + 8i))];
                  }
                  if (v3137) {
                    most_1 = view[101u];
                  } else {
                    most_1 = 330.0f;
                  }
                  v6348 = k0_2 >= 0i;  // City.java:471
                  if (v6348) {
                    if (k0_2 != 0i) {
                      if (k0_2 != 1i) {
                        v8382 = 690.0f;
                      } else {
                        v8382 = 2900.0f;
                      }
                    } else {
                      v8382 = -3147.0f;
                    }
                    v7543 = (((v3129 - v8382) + 320.0f) + 100.0f) + f32(k0_2 * 700i);
                  } else {
                    v7543 = v3129 + 1500.0f;
                  }
                  if (v6348) {
                    if (k0_2 != 0i) {
                      if (k0_2 != 1i) {
                        v8688 = -1650.0f;
                      } else {
                        v8688 = 320.0f;
                      }
                    } else {
                      v8688 = -1915.0f;
                    }
                    v8377 = ((v8688 + 320.0f) + 100.0f) - v3131;
                  } else {
                    v8377 = 1500.0f - v3131;
                  }
                  if (v6348) {
                    left_7 = 103.0f + f32(k0_2 * 700i);
                  } else {
                    left_7 = 1.0f;
                  }
                  if (v6348) {
                    up_17 = 103.0f;
                  } else {
                    up_17 = 1.0f;
                  }
                  if (v6348) {
                    wide_3 = 634.0f;
                  } else {
                    wide_3 = 2998.0f;
                  }
                  v6357 = left_7 + wide_3;  // City.java:534
                  v6358 = up_17 + wide_3;  // City.java:534
                  v6359 = (tc_isnan(reach_2) || tc_isnan(0.0f)) || (reach_2 <= 0.0f);  // City.java:560
                  i_13 = 0i;
                  state_10 = 0i;
                  t_11 = 0.05f;
                  found_16 = 0.0f;
                  loop {
                    if (i_13 >= 3000i) {
                      break;
                    } else {
                      if (state_10 != 0i) {
                        break;
                      } else {
                        switch (0i) {
                        default: {
                          switch (0i) {
                          default: {
                            x_7 = v7543 + (t_11 * lx);  // City.java:531
                            y_8 = v8377 + (t_11 * ey);  // City.java:532
                            z_7 = v3134 + (t_11 * lz);  // City.java:533
                            if (!(x_7 < left_7)) {
                              if (!(y_8 < up_17)) {
                                if (!(x_7 > v6357)) {
                                  if (!(y_8 > v6358)) {
                                    if (!((tc_isnan(z_7) || tc_isnan(most_1)) || (z_7 <= most_1))) {
                                      if (v251) {
                                        break;
                                      }
                                    }
                                    if ((tc_isnan(t_11) || tc_isnan(900.0f)) || (t_11 <= 900.0f)) {
                                      bx_27 = floor(x_7 * 0.015625f) * 64.0f;  // City.java:492
                                      by_27 = floor(y_8 * 0.015625f) * 64.0f;  // City.java:493
                                      if (v253) {
                                        if (v255) {
                                          tx_6 = 1.0e9f;
                                        } else {
                                          tx_6 = (bx_27 - x_7) / lx;
                                        }
                                      } else {
                                        tx_6 = ((bx_27 + 64.0f) - x_7) / lx;
                                      }
                                      if (v256) {
                                        if (v257) {
                                          ty_6 = 1.0e9f;
                                        } else {
                                          ty_6 = (by_27 - y_8) / ey;
                                        }
                                      } else {
                                        ty_6 = ((by_27 + 64.0f) - y_8) / ey;
                                      }
                                      v7556 = tc_fmax(0.0f, tc_fmin(tx_6, ty_6)) + 0.02f;  // City.java:496
                                      low_6 = tc_fmin(z_7, z_7 + (v7556 * lz));  // City.java:538
                                      v7559 = tc_f2i(y_8);  // City.java:539
                                      v7560 = v7559 / 64i;  // City.java:539
                                      v7563 = tc_f2i(x_7);  // City.java:539
                                      v7564 = v7563 / 64i;  // City.java:539
                                      if ((tc_isnan(low_6) || tc_isnan(high[u32(((bigs_2 + (v7560 * 47i)) + v7564))])) || (low_6 > high[u32(((bigs_2 + (v7560 * 47i)) + v7564))])) {
                                        out_4 = v7556;
                                        state_11 = state_10;
                                        found_21 = found_16;
                                      } else {
                                        bx_28 = floor(x_7 * 0.125f) * 8.0f;  // City.java:492
                                        by_28 = floor(y_8 * 0.125f) * 8.0f;  // City.java:493
                                        if (v253) {
                                          if (v255) {
                                            tx_7 = 1.0e9f;
                                          } else {
                                            tx_7 = (bx_28 - x_7) / lx;
                                          }
                                        } else {
                                          tx_7 = ((bx_28 + 8.0f) - x_7) / lx;
                                        }
                                        if (v256) {
                                          if (v257) {
                                            ty_7 = 1.0e9f;
                                          } else {
                                            ty_7 = (by_28 - y_8) / ey;
                                          }
                                        } else {
                                          ty_7 = ((by_28 + 8.0f) - y_8) / ey;
                                        }
                                        v7581 = tc_fmax(0.0f, tc_fmin(tx_7, ty_7)) + 0.02f;  // City.java:496
                                        low_7 = tc_fmin(z_7, z_7 + (v7581 * lz));  // City.java:541
                                        v7584 = v7559 / 8i;  // City.java:542
                                        v7587 = v7563 / 8i;  // City.java:542
                                        if ((tc_isnan(low_7) || tc_isnan(high[u32(((smalls_2 + (v7584 * 375i)) + v7587))])) || (low_7 > high[u32(((smalls_2 + (v7584 * 375i)) + v7587))])) {
                                          out_4 = v7581;
                                          state_11 = state_10;
                                          found_21 = found_16;
                                        } else {
                                          floor_11 = floor(x_7);  // City.java:492
                                          floor_12 = floor(y_8);  // City.java:493
                                          if (v253) {
                                            if (v255) {
                                              tx_8 = 1.0e9f;
                                            } else {
                                              tx_8 = (floor_11 - x_7) / lx;
                                            }
                                          } else {
                                            tx_8 = ((floor_11 + 1.0f) - x_7) / lx;
                                          }
                                          if (v256) {
                                            if (v257) {
                                              ty_8 = 1.0e9f;
                                            } else {
                                              ty_8 = (floor_12 - y_8) / ey;
                                            }
                                          } else {
                                            ty_8 = ((floor_12 + 1.0f) - y_8) / ey;
                                          }
                                          v7604 = tc_fmax(0.0f, tc_fmin(tx_8, ty_8)) + 0.02f;  // City.java:496
                                          v7606 = z_7 + (v7604 * lz);  // City.java:544
                                          low_8 = tc_fmin(z_7, v7606);  // City.java:544
                                          cell_3 = (v7559 * 3000i) + v7563;  // City.java:545
                                          if ((tc_isnan(low_8) || tc_isnan((high[u32((cells_2 + cell_3))] + 0.3f))) || (low_8 > (high[u32((cells_2 + cell_3))] + 0.3f))) {
                                            out_4 = v7604;
                                            state_11 = state_10;
                                            found_21 = found_16;
                                          } else {
                                            switch (0i) {
                                            default: {
                                              gx_35 = tc_fmax(0.0f, tc_fmin(2998.99f, x_7 - 0.5f));  // City.java:174
                                              gy_35 = tc_fmax(0.0f, tc_fmin(2998.99f, y_8 - 0.5f));  // City.java:175
                                              ix_52 = tc_f2i(gx_35);  // City.java:176
                                              iy_52 = tc_f2i(gy_35);  // City.java:177
                                              fx_69 = gx_35 - f32(ix_52);  // City.java:178
                                              fy_69 = gy_35 - f32(iy_52);  // City.java:179
                                              at_59 = (here_2 + (iy_52 * 3000i)) + ix_52;  // City.java:180
                                              v6397 = 1.0f - fx_69;  // City.java:181
                                              a_45 = z_7 - ((((ground[u32(at_59)] * v6397) + (ground[u32((at_59 + 1i))] * fx_69)) * (1.0f - fy_69)) + (((ground[u32((at_59 + 3000i))] * v6397) + (ground[u32(((at_59 + 3000i) + 1i))] * fx_69)) * fy_69));  // City.java:548
                                              gx_36 = tc_fmax(0.0f, tc_fmin(2998.99f, (x_7 + (v7604 * lx)) - 0.5f));  // City.java:174
                                              gy_36 = tc_fmax(0.0f, tc_fmin(2998.99f, (y_8 + (v7604 * ey)) - 0.5f));  // City.java:175
                                              ix_53 = tc_f2i(gx_36);  // City.java:176
                                              iy_53 = tc_f2i(gy_36);  // City.java:177
                                              fx_70 = gx_36 - f32(ix_53);  // City.java:178
                                              fy_70 = gy_36 - f32(iy_53);  // City.java:179
                                              at_60 = (here_2 + (iy_53 * 3000i)) + ix_53;  // City.java:180
                                              v6431 = 1.0f - fx_70;  // City.java:181
                                              b_52 = v7606 - ((((ground[u32(at_60)] * v6431) + (ground[u32((at_60 + 1i))] * fx_70)) * (1.0f - fy_70)) + (((ground[u32((at_60 + 3000i))] * v6431) + (ground[u32(((at_60 + 3000i) + 1i))] * fx_70)) * fy_70));  // City.java:549
                                              if (!(a_45 <= 0.0f)) {
                                                if ((tc_isnan(b_52) || tc_isnan(0.0f)) || (b_52 > 0.0f)) {
                                                  best_15 = 1.0e9f;
                                                  break;
                                                }
                                              }
                                              if ((tc_isnan(a_45) || tc_isnan(0.0f)) || (a_45 > 0.0f)) {
                                                best_14 = t_11 + ((v7604 * a_45) / (a_45 - b_52));
                                              } else {
                                                best_14 = t_11;
                                              }
                                              light[u32((3i * id))] = (-1.0f);  // City.java:552
                                              best_15 = best_14;
                                            }
                                            }
                                            if (v6348) {
                                              layer_4 = 8i;
                                            } else {
                                              layer_4 = 0i;
                                            }
                                            v6459 = t_11 + v7604;  // City.java:556
                                            layer_5 = layer_4;
                                            best_16 = best_15;
                                            loop {
                                              if (v6348) {
                                                v6460 = 9i;
                                              } else {
                                                v6460 = 8i;
                                              }
                                              if (layer_5 >= v6460) {
                                                thing_4 = things[u32((here_2 + cell_3))];  // City.java:559
                                                if (v6359) {
                                                  best_20 = best_16;
                                                } else {
                                                  if ((thing_4 & 1023i) <= 0i) {
                                                    best_20 = best_16;
                                                  } else {
                                                    if (((thing_4 >> 26u) & 1i) != 0i) {
                                                      best_20 = best_16;
                                                    } else {
                                                      j_2 = 0i;
                                                      best_18 = best_16;
                                                      loop {
                                                        if (j_2 >= 4i) {
                                                          best_20 = best_18;
                                                          break;
                                                        } else {
                                                          s_8 = t_11 + (((f32(j_2) + 0.5f) * 0.25f) * v7604);  // City.java:562
                                                          if ((tc_isnan(s_8) || tc_isnan(best_18)) || (s_8 >= best_18)) {
                                                            best_19 = best_18;
                                                          } else {
                                                            if (v3137) {
                                                              v6485 = 0i;
                                                            } else {
                                                              v6485 = 1i;
                                                            }
                                                            v6487 = v7543 + (s_8 * lx);  // City.java:563
                                                            v6489 = v8377 + (s_8 * ey);  // City.java:563
                                                            v6493 = (v3134 + (s_8 * lz)) - ground[u32((here_2 + cell_3))];  // City.java:563
                                                            v6494 = v6485 == 0i;  // City.java:435
                                                            if (v6494) {
                                                              from_8 = 0i;
                                                            } else {
                                                              from_8 = 9000000i;
                                                            }
                                                            thing_5 = things[u32(((from_8 + (max(0i, min(2999i, tc_f2i(v6489))) * 3000i)) + max(0i, min(2999i, tc_f2i(v6487)))))];  // City.java:436
                                                            gx_37 = tc_fmax(0.0f, tc_fmin(2998.99f, v6487 - 0.5f));  // City.java:186
                                                            gy_37 = tc_fmax(0.0f, tc_fmin(2998.99f, v6489 - 0.5f));  // City.java:187
                                                            ix_54 = tc_f2i(gx_37);  // City.java:188
                                                            iy_54 = tc_f2i(gy_37);  // City.java:189
                                                            fx_71 = gx_37 - f32(ix_54);  // City.java:190
                                                            fy_71 = gy_37 - f32(iy_54);  // City.java:191
                                                            at_63 = (from_8 + (iy_54 * 3000i)) + ix_54;  // City.java:192
                                                            v7767 = 1.0f - fx_71;  // City.java:193
                                                            a_50 = (f32(things[u32(at_63)] & 1023i) * v7767) + (f32(things[u32((at_63 + 1i))] & 1023i) * fx_71);  // City.java:193
                                                            b_56 = (f32(things[u32((at_63 + 3000i))] & 1023i) * v7767) + (f32(things[u32(((at_63 + 3000i) + 1i))] & 1023i) * fx_71);  // City.java:194
                                                            v7791 = 0.25f * ((a_50 * (1.0f - fy_71)) + (b_56 * fy_71));  // City.java:195
                                                            if (v6494) {
                                                              max_53 = tc_fmax(0.0f, tc_fmin(1.0f, (reach_2 - (f32((thing_5 >> 10u) & 255i) * 10.5f)) / 90.0f));  // City.java:43
                                                              v7809 = (max_53 * max_53) * (3.0f - (2.0f * max_53));
                                                            } else {
                                                              v7809 = 1.0f;
                                                            }
                                                            high_11 = v7791 * v7809;  // City.java:437
                                                            if (v6494) {
                                                              gx_38 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * v6487) - 0.5f));  // City.java:200
                                                              gy_38 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * v6489) - 0.5f));  // City.java:201
                                                              ix_55 = tc_f2i(gx_38);  // City.java:202
                                                              iy_55 = tc_f2i(gy_38);  // City.java:203
                                                              fx_72 = gx_38 - f32(ix_55);  // City.java:204
                                                              fy_72 = gy_38 - f32(iy_55);  // City.java:205
                                                              at_64 = (108000000i + (iy_55 * 6000i)) + ix_55;  // City.java:206
                                                              v7832 = 1.0f - fx_72;  // City.java:207
                                                              a_51 = (f32((photo[u32(at_64)] >> 16u) & 255i) * v7832) + (f32((photo[u32((at_64 + 1i))] >> 16u) & 255i) * fx_72);  // City.java:207
                                                              b_57 = (f32((photo[u32((at_64 + 6000i))] >> 16u) & 255i) * v7832) + (f32((photo[u32(((at_64 + 6000i) + 1i))] >> 16u) & 255i) * fx_72);  // City.java:208
                                                              d_8 = (((a_51 * (1.0f - fy_72)) + (b_57 * fy_72)) - 128.0f) * 0.0625f;
                                                            } else {
                                                              d_8 = -8.0f;
                                                            }
                                                            switch (0i) {
                                                            default: {
                                                              round_2 = high_11 * (0.55f + (0.45f * tc_fmax(0.0f, tc_fmin(1.0f, (-d_8) * 0.7f))));  // City.java:439
                                                              if (!((tc_isnan(d_8) || tc_isnan(0.0f)) || (d_8 >= 0.0f))) {
                                                                if (!(((thing_5 >> 26u) & 1i) != 0i)) {
                                                                  if (!((tc_isnan(v6493) || tc_isnan(round_2)) || (v6493 >= round_2))) {
                                                                    if (!((tc_isnan(v6493) || tc_isnan((0.28f * high_11))) || (v6493 <= (0.28f * high_11)))) {
                                                                      is_45 = 1i;
                                                                      break;
                                                                    }
                                                                  }
                                                                }
                                                              }
                                                              is_45 = 0i;
                                                            }
                                                            }
                                                            if (is_45 == 0i) {
                                                              is_47 = is_45;
                                                            } else {
                                                              switch (0i) {
                                                              default: {
                                                                h_187 = (((tc_f2i(v6487 * 1.3f) * 31i) + tc_f2i((v6493 * 1.3f) + 40.0f)) * 374761393i) + (tc_f2i(v6489 * 1.3f) * 668265263i);  // City.java:56
                                                                h_188 = (h_187 ^ bitcast<i32>(bitcast<u32>(h_187) >> 13u)) * 1274126177i;  // City.java:57
                                                                if (!((tc_isnan((f32((h_188 ^ bitcast<i32>(bitcast<u32>(h_188) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.25f)) || ((f32((h_188 ^ bitcast<i32>(bitcast<u32>(h_188) >> 16u)) & 65535i) * 1.5258789e-5f) <= 0.25f))) {
                                                                  h_189 = (((tc_f2i(v6487 * 5.5f) * 31i) + tc_f2i((v6493 * 5.5f) + 40.0f)) * 374761393i) + (tc_f2i(v6489 * 5.5f) * 668265263i);  // City.java:56
                                                                  h_190 = (h_189 ^ bitcast<i32>(bitcast<u32>(h_189) >> 13u)) * 1274126177i;  // City.java:57
                                                                  if (!((tc_isnan((f32((h_190 ^ bitcast<i32>(bitcast<u32>(h_190) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_190 ^ bitcast<i32>(bitcast<u32>(h_190) >> 16u)) & 65535i) * 1.5258789e-5f) <= 0.45f))) {
                                                                    is_46 = 1i;
                                                                    break;
                                                                  }
                                                                }
                                                                is_46 = 0i;
                                                              }
                                                              }
                                                              is_47 = is_46;
                                                            }
                                                            if (is_47 == 0i) {
                                                              best_19 = best_18;
                                                            } else {
                                                              light[u32((3i * id))] = (-2.0f);  // City.java:565
                                                              best_19 = s_8;
                                                            }
                                                          }
                                                          j_2 = j_2 + 1i;  // City.java:561
                                                          best_18 = best_19;
                                                        }
                                                      }
                                                    }
                                                  }
                                                }
                                                if ((tc_isnan(best_20) || tc_isnan(1.0e9f)) || (best_20 >= 1.0e9f)) {
                                                  out_4 = v7604;
                                                  state_11 = state_10;
                                                  found_21 = found_16;
                                                  break;
                                                } else {
                                                  out_4 = v7604;
                                                  state_11 = 1i;
                                                  found_21 = best_20;
                                                  break;
                                                }
                                              } else {
                                                switch (0i) {
                                                default: {
                                                  if (!(layer_5 == 8i)) {
                                                    switch (0i) {
                                                    default: {
                                                      switch (0i) {
                                                      default: {
                                                        if (!(layer_5 == 0i)) {
                                                          if (layer_5 != 1i) {
                                                            if (layer_5 != 2i) {
                                                              if (!((tc_isnan(view[u32(((t0 + layer_5) - 3i))]) || tc_isnan(0.0f)) || (view[u32(((t0 + layer_5) - 3i))] <= 0.0f))) {
                                                                break;
                                                              }
                                                            } else {
                                                              if (!((tc_isnan(view[u32((t0 + 7i))]) || tc_isnan(0.0f)) || (view[u32((t0 + 7i))] <= 0.0f))) {
                                                                break;
                                                              }
                                                            }
                                                          } else {
                                                            if (!((tc_isnan(view[u32((t0 + 6i))]) || tc_isnan(0.0f)) || (view[u32((t0 + 6i))] <= 0.0f))) {
                                                              break;
                                                            }
                                                          }
                                                          v7625 = 0i;
                                                          jump = 11i; break;
                                                        }
                                                      }
                                                      }
                                                      if (jump == 11i) {
                                                        jump = 0i;
                                                        break;
                                                      }
                                                      v7625 = 1i;
                                                    }
                                                    }
                                                    if (v7625 == 0i) {
                                                      best_17 = best_16;
                                                      break;
                                                    }
                                                  }
                                                  what_5 = shapes[u32(((4i + (layer_5 * 9000000i)) + cell_3))];  // City.java:331
                                                  if (what_5 == 0i) {
                                                    found_20 = 1.0e9f;
                                                  } else {
                                                    v7627 = what_5 <= 0i;  // City.java:333
                                                    if (v7627) {
                                                      what_6 = shapes[u32(((4i + (layer_5 * 9000000i)) + cell_3))];  // City.java:237
                                                      if (what_6 >= 0i) {
                                                        is_43 = what_6;
                                                      } else {
                                                        at_61 = (shapes[0u] - what_6) - 1i;  // City.java:240
                                                        is_41 = shapes[u32(at_61)];  // City.java:241
                                                        many_7 = shapes[u32((at_61 + 1i))];  // City.java:242
                                                        v8397 = cell_3 % 3000i;  // City.java:243
                                                        mx_10 = f32(v8397) + 0.513f;  // City.java:243
                                                        v8400 = cell_3 / 3000i;  // City.java:244
                                                        my_10 = f32(v8400) + 0.507f;  // City.java:244
                                                        dx_5 = x_7 - mx_10;  // City.java:245
                                                        dy_5 = y_8 - my_10;  // City.java:246
                                                        v8403 = at_61 + 2i;  // City.java:249
                                                        i_14 = 0i;
                                                        last_12 = 0.0f;
                                                        loop {
                                                          if (i_14 >= many_7) {
                                                            is_43 = is_41;
                                                            break;
                                                          } else {
                                                            wall_7 = shapes[u32((v8403 + i_14))];  // City.java:249
                                                            w_8 = shapes[2u] + (wall_7 * 7i);  // City.java:250
                                                            ax_9 = forms[u32(w_8)];  // City.java:251
                                                            ay_9 = forms[u32((w_8 + 1i))];  // City.java:252
                                                            bx_29 = forms[u32((w_8 + 2i))] - ax_9;  // City.java:253
                                                            by_29 = forms[u32((w_8 + 3i))] - ay_9;  // City.java:254
                                                            turn_5 = (bx_29 * dy_5) - (by_29 * dx_5);  // City.java:255
                                                            if (turn_5 == 0.0f) {
                                                              last_13 = last_12;
                                                              is_42 = is_41;
                                                            } else {
                                                              v8421 = mx_10 - ax_9;  // City.java:257
                                                              v8423 = my_10 - ay_9;  // City.java:257
                                                              s_6 = ((by_29 * v8421) - (bx_29 * v8423)) / turn_5;  // City.java:257
                                                              along_6 = ((dy_5 * v8421) - (dx_5 * v8423)) / turn_5;  // City.java:258
                                                              if ((tc_isnan(s_6) || tc_isnan(last_12)) || (s_6 <= last_12)) {
                                                                last_13 = last_12;
                                                                is_42 = is_41;
                                                              } else {
                                                                if ((tc_isnan(s_6) || tc_isnan(1.0f)) || (s_6 > 1.0f)) {
                                                                  last_13 = last_12;
                                                                  is_42 = is_41;
                                                                } else {
                                                                  if ((tc_isnan(along_6) || tc_isnan(0.0f)) || (along_6 < 0.0f)) {
                                                                    last_13 = last_12;
                                                                    is_42 = is_41;
                                                                  } else {
                                                                    if ((tc_isnan(along_6) || tc_isnan(1.0f)) || (along_6 > 1.0f)) {
                                                                      last_13 = last_12;
                                                                      is_42 = is_41;
                                                                    } else {
                                                                      v8435 = shapes[1u] + (2i * wall_7);  // City.java:261
                                                                      if ((tc_isnan(turn_5) || tc_isnan(0.0f)) || (turn_5 <= 0.0f)) {
                                                                        v8437 = 1i;
                                                                      } else {
                                                                        v8437 = 0i;
                                                                      }
                                                                      is_42 = shapes[u32((v8435 + v8437))];  // City.java:261
                                                                      last_13 = s_6;
                                                                    }
                                                                  }
                                                                }
                                                              }
                                                            }
                                                            i_14 = i_14 + 1i;  // City.java:248
                                                            last_12 = last_13;
                                                            is_41 = is_42;
                                                          }
                                                        }
                                                      }
                                                      now_13 = is_43;
                                                    } else {
                                                      now_13 = what_5;
                                                    }
                                                    if (v7627) {
                                                      at_62 = (shapes[0u] - what_5) - 1i;
                                                    } else {
                                                      at_62 = 0i;
                                                    }
                                                    if (v7627) {
                                                      many_8 = shapes[u32((at_62 + 1i))];
                                                    } else {
                                                      many_8 = 0i;
                                                    }
                                                    v7635 = at_62 + 2i;  // City.java:345
                                                    v7636 = layer_5 != 0i;  // City.java:97
                                                    v7637 = layer_5 != 1i;  // City.java:101
                                                    v7638 = layer_5 != 2i;  // City.java:103
                                                    v7639 = layer_5 != 8i;  // City.java:105
                                                    v7640 = layer_5 <= 2i;  // City.java:107
                                                    step_7 = 0i;
                                                    go_13 = 1i;
                                                    a_46 = t_11;
                                                    wall_8 = -1i;
                                                    now_14 = now_13;
                                                    before_8 = 0i;
                                                    found_17 = 1.0e9f;
                                                    loop {
                                                      if (step_7 >= 14i) {
                                                        found_20 = found_17;
                                                        break;
                                                      } else {
                                                        if (go_13 == 0i) {
                                                          found_20 = found_17;
                                                          break;
                                                        } else {
                                                          i_15 = 0i;
                                                          next_4 = v6459;
                                                          through_4 = -1i;
                                                          left_8 = 0i;
                                                          loop {
                                                            if (i_15 >= many_8) {
                                                              break;
                                                            } else {
                                                              switch (0i) {
                                                              default: {
                                                                one_10 = shapes[u32((v7635 + i_15))];  // City.java:345
                                                                w_9 = shapes[2u] + (one_10 * 7i);  // City.java:346
                                                                ax_10 = v7543 - forms[u32(w_9)];  // City.java:347
                                                                ay_10 = v8377 - forms[u32((w_9 + 1i))];  // City.java:348
                                                                bx_30 = forms[u32((w_9 + 2i))] - forms[u32(w_9)];  // City.java:349
                                                                by_30 = forms[u32((w_9 + 3i))] - forms[u32((w_9 + 1i))];  // City.java:350
                                                                turn_6 = (bx_30 * ey) - (by_30 * lx);  // City.java:351
                                                                if (turn_6 == 0.0f) {
                                                                  next_5 = next_4;
                                                                  through_5 = through_4;
                                                                  left_10 = left_8;
                                                                } else {
                                                                  s_7 = ((by_30 * ax_10) - (bx_30 * ay_10)) / turn_6;  // City.java:353
                                                                  if (!(s_7 > a_46)) {
                                                                    if ((tc_isnan(s_7) || tc_isnan(a_46)) || (s_7 != a_46)) {
                                                                      next_5 = next_4;
                                                                      through_5 = through_4;
                                                                      left_10 = left_8;
                                                                      break;
                                                                    } else {
                                                                      if (one_10 <= wall_8) {
                                                                        next_5 = next_4;
                                                                        through_5 = through_4;
                                                                        left_10 = left_8;
                                                                        break;
                                                                      }
                                                                    }
                                                                  }
                                                                  if ((tc_isnan(s_7) || tc_isnan(next_4)) || (s_7 >= next_4)) {
                                                                    next_5 = next_4;
                                                                    through_5 = through_4;
                                                                    left_10 = left_8;
                                                                  } else {
                                                                    if ((tc_isnan(abs(bx_30)) || tc_isnan(abs(by_30))) || (abs(bx_30) <= abs(by_30))) {
                                                                      along_7 = (ay_10 + (s_7 * ey)) / by_30;
                                                                    } else {
                                                                      along_7 = (ax_10 + (s_7 * lx)) / bx_30;
                                                                    }
                                                                    if ((tc_isnan(along_7) || tc_isnan((-1.0e-4f))) || (along_7 < (-1.0e-4f))) {
                                                                      next_5 = next_4;
                                                                      through_5 = through_4;
                                                                      left_10 = left_8;
                                                                    } else {
                                                                      if ((tc_isnan(along_7) || tc_isnan(1.0001f)) || (along_7 > 1.0001f)) {
                                                                        next_5 = next_4;
                                                                        through_5 = through_4;
                                                                        left_10 = left_8;
                                                                      } else {
                                                                        if ((tc_isnan(turn_6) || tc_isnan(0.0f)) || (turn_6 <= 0.0f)) {
                                                                          left_9 = 0i;
                                                                        } else {
                                                                          left_9 = 1i;
                                                                        }
                                                                        next_5 = s_7;
                                                                        through_5 = one_10;
                                                                        left_10 = left_9;
                                                                      }
                                                                    }
                                                                  }
                                                                }
                                                              }
                                                              }
                                                              i_15 = i_15 + 1i;  // City.java:344
                                                              next_4 = next_5;
                                                              through_4 = through_5;
                                                              left_8 = left_10;
                                                            }
                                                          }
                                                          if (now_14 <= 0i) {
                                                            go_15 = go_13;
                                                            found_19 = found_17;
                                                          } else {
                                                            switch (0i) {
                                                            default: {
                                                              r_14 = now_14 * 17i;  // City.java:91
                                                              max_49 = tc_fmax(0.0f, tc_fmin(1.0f, (view[u32((t0 + 6i))] - (forms[u32((r_14 + 13i))] * 10.5f)) / 90.0f));  // City.java:43
                                                              v7706 = (max_49 * max_49) * (3.0f - (2.0f * max_49));  // City.java:52
                                                              year_4 = view[u32((t0 + 5i))];  // City.java:93
                                                              step_8 = forms[u32((r_14 + 14i))];  // City.java:94
                                                              came_4 = forms[u32((r_14 + 15i))];  // City.java:95
                                                              if (!v7636) {
                                                                if (!((tc_isnan(step_8) || tc_isnan(0.0f)) || (step_8 <= 0.0f))) {
                                                                  v8443 = step_8 - tc_fmin(4.0f, step_8);  // City.java:98
                                                                  max_50 = tc_fmax(0.0f, tc_fmin(1.0f, (year_4 - v8443) / (step_8 - v8443)));  // City.java:43
                                                                  is_44 = (max_50 * max_50) * (3.0f - (2.0f * max_50));
                                                                  break;
                                                                }
                                                              }
                                                              if (!v7636) {
                                                                if (!((tc_isnan(came_4) || tc_isnan(0.0f)) || (came_4 <= 0.0f))) {
                                                                  v8454 = came_4 - 1.0f;  // City.java:100
                                                                  max_51 = tc_fmax(0.0f, tc_fmin(1.0f, (year_4 - v8454) / (came_4 - v8454)));  // City.java:43
                                                                  is_44 = v7706 * ((max_51 * max_51) * (3.0f - (2.0f * max_51)));  // City.java:100
                                                                  break;
                                                                }
                                                              }
                                                              if (v7637) {
                                                                if (v7638) {
                                                                  if (v7639) {
                                                                    if (v7640) {
                                                                      is_44 = v7706;
                                                                    } else {
                                                                      is_44 = view[u32(((t0 + layer_5) - 3i))] * (1.0f - v7706);  // City.java:108
                                                                    }
                                                                  } else {
                                                                    is_44 = view[u32((t0 + 8i))];  // City.java:106
                                                                  }
                                                                } else {
                                                                  is_44 = view[u32((t0 + 7i))];  // City.java:104
                                                                }
                                                              } else {
                                                                v8464 = came_4 - 1.0f;  // City.java:102
                                                                max_52 = tc_fmax(0.0f, tc_fmin(1.0f, (year_4 - v8464) / (came_4 - v8464)));  // City.java:43
                                                                is_44 = v7706 * (1.0f - ((max_52 * max_52) * (3.0f - (2.0f * max_52))));  // City.java:102
                                                              }
                                                            }
                                                            }
                                                            if ((tc_isnan(is_44) || tc_isnan(0.002f)) || (is_44 <= 0.002f)) {
                                                              go_15 = go_13;
                                                              found_19 = found_17;
                                                            } else {
                                                              x_8 = v7543 - forms[u32((r_14 + 3i))];  // City.java:308
                                                              y_9 = v8377 - forms[u32((r_14 + 4i))];  // City.java:309
                                                              z_8 = v3134 - forms[u32((r_14 + 12i))];  // City.java:310
                                                              steep_17 = forms[u32((r_14 + 5i))];  // City.java:290
                                                              if ((tc_isnan(steep_17) || tc_isnan(0.0f)) || (steep_17 != 0.0f)) {
                                                                if ((tc_isnan(steep_17) || tc_isnan(0.0f)) || (steep_17 <= 0.0f)) {
                                                                  v8695 = 3i;
                                                                } else {
                                                                  v8695 = 4i;
                                                                }
                                                              } else {
                                                                v8695 = 1i;
                                                              }
                                                              k_19 = 0i;
                                                              b_53 = next_4;
                                                              a_47 = a_46;
                                                              loop {
                                                                if (k_19 >= v8695) {
                                                                  break;
                                                                } else {
                                                                  steep_18 = forms[u32((r_14 + 5i))];  // City.java:271
                                                                  forms_val_17 = forms[u32(r_14)];  // City.java:272
                                                                  if ((tc_isnan(steep_18) || tc_isnan(0.0f)) || (steep_18 != 0.0f)) {
                                                                    cos_11 = forms[u32((r_14 + 6i))];  // City.java:276
                                                                    sin_11 = forms[u32((r_14 + 7i))];  // City.java:277
                                                                    u_12 = (x_8 * cos_11) + (y_9 * sin_11);  // City.java:278
                                                                    v_15 = (y_9 * cos_11) - (x_8 * sin_11);  // City.java:279
                                                                    if ((tc_isnan(steep_18) || tc_isnan(0.0f)) || (steep_18 <= 0.0f)) {
                                                                      if (k_19 != 2i) {
                                                                        v8724 = -steep_18;  // City.java:283
                                                                        forms_val_18 = forms[u32((r_14 + 1i))];  // City.java:283
                                                                        if (k_19 != 0i) {
                                                                          v8728 = -v_15;
                                                                        } else {
                                                                          v8728 = v_15;
                                                                        }
                                                                        v8731 = v8724 * (forms_val_18 + v8728);
                                                                      } else {
                                                                        v8731 = forms[u32((r_14 + 2i))];
                                                                      }
                                                                      h_184 = forms_val_17 + v8731;  // City.java:283
                                                                    } else {
                                                                      if (k_19 != 0i) {
                                                                        if (k_19 != 1i) {
                                                                          if (k_19 != 2i) {
                                                                            v8720 = -v_15;
                                                                          } else {
                                                                            v8720 = v_15;
                                                                          }
                                                                        } else {
                                                                          v8720 = -u_12;
                                                                        }
                                                                      } else {
                                                                        v8720 = u_12;
                                                                      }
                                                                      h_184 = forms_val_17 - (steep_18 * v8720);  // City.java:281
                                                                    }
                                                                  } else {
                                                                    h_184 = forms_val_17 + ((forms[u32((r_14 + 1i))] * x_8) + (forms[u32((r_14 + 2i))] * y_9));  // City.java:274
                                                                  }
                                                                  above_9 = z_8 - (is_44 * h_184);  // City.java:315
                                                                  steep_19 = forms[u32((r_14 + 5i))];  // City.java:271
                                                                  h_185 = forms[u32(r_14)] * 0.0f;  // City.java:272
                                                                  if ((tc_isnan(steep_19) || tc_isnan(0.0f)) || (steep_19 != 0.0f)) {
                                                                    cos_12 = forms[u32((r_14 + 6i))];  // City.java:276
                                                                    sin_12 = forms[u32((r_14 + 7i))];  // City.java:277
                                                                    u_13 = (lx * cos_12) + (ey * sin_12);  // City.java:278
                                                                    v_16 = (ey * cos_12) - (lx * sin_12);  // City.java:279
                                                                    if ((tc_isnan(steep_19) || tc_isnan(0.0f)) || (steep_19 <= 0.0f)) {
                                                                      if (k_19 != 2i) {
                                                                        v8841 = -steep_19;  // City.java:283
                                                                        v8843 = forms[u32((r_14 + 1i))] * 0.0f;  // City.java:283
                                                                        if (k_19 != 0i) {
                                                                          v8846 = -v_16;
                                                                        } else {
                                                                          v8846 = v_16;
                                                                        }
                                                                        v8849 = v8841 * (v8843 + v8846);
                                                                      } else {
                                                                        v8849 = forms[u32((r_14 + 2i))] * 0.0f;
                                                                      }
                                                                      h_186 = h_185 + v8849;  // City.java:283
                                                                    } else {
                                                                      if (k_19 != 0i) {
                                                                        if (k_19 != 1i) {
                                                                          if (k_19 != 2i) {
                                                                            v8836 = -v_16;
                                                                          } else {
                                                                            v8836 = v_16;
                                                                          }
                                                                        } else {
                                                                          v8836 = -u_13;
                                                                        }
                                                                      } else {
                                                                        v8836 = u_13;
                                                                      }
                                                                      h_186 = h_185 - (steep_19 * v8836);  // City.java:281
                                                                    }
                                                                  } else {
                                                                    h_186 = h_185 + ((forms[u32((r_14 + 1i))] * lx) + (forms[u32((r_14 + 2i))] * ey));  // City.java:274
                                                                  }
                                                                  rise_2 = lz - (is_44 * h_186);  // City.java:316
                                                                  if ((tc_isnan(abs(rise_2)) || tc_isnan(1.0e-7f)) || (abs(rise_2) >= 1.0e-7f)) {
                                                                    if ((tc_isnan(rise_2) || tc_isnan(0.0f)) || (rise_2 >= 0.0f)) {
                                                                      b_55 = tc_fmin(b_53, (-above_9) / rise_2);  // City.java:322
                                                                      a_48 = a_47;
                                                                    } else {
                                                                      a_48 = tc_fmax(a_47, (-above_9) / rise_2);  // City.java:320
                                                                      b_55 = b_53;
                                                                    }
                                                                  } else {
                                                                    if ((tc_isnan(above_9) || tc_isnan(0.0f)) || (above_9 <= 0.0f)) {
                                                                      b_54 = b_53;
                                                                    } else {
                                                                      b_54 = -1.0f;
                                                                    }
                                                                    b_55 = b_54;
                                                                    a_48 = a_47;
                                                                  }
                                                                  k_19 = k_19 + 1i;  // City.java:314
                                                                  b_53 = b_55;
                                                                  a_47 = a_48;
                                                                }
                                                              }
                                                              if ((tc_isnan(a_47) || tc_isnan(b_53)) || (a_47 > b_53)) {
                                                                v8490 = 1.0e9f;
                                                              } else {
                                                                v8490 = a_47;
                                                              }
                                                              if ((tc_isnan(v8490) || tc_isnan(best_16)) || (v8490 >= best_16)) {
                                                                found_18 = found_17;
                                                              } else {
                                                                light[u32((3i * id))] = f32((now_14 * 9i) + layer_5);  // City.java:370
                                                                if ((tc_isnan(v8490) || tc_isnan(a_46)) || (v8490 > a_46)) {
                                                                  v7729 = -1.0f;
                                                                } else {
                                                                  v7729 = f32(wall_8);
                                                                }
                                                                light[u32(((3i * id) + 1i))] = v7729;  // City.java:371
                                                                light[u32(((3i * id) + 2i))] = f32(before_8);  // City.java:372
                                                                found_18 = v8490;
                                                              }
                                                              if ((tc_isnan(v8490) || tc_isnan(1.0e9f)) || (v8490 != 1.0e9f)) {
                                                                go_14 = 0i;
                                                              } else {
                                                                go_14 = 1i;
                                                              }
                                                              go_15 = go_14;
                                                              found_19 = found_18;
                                                            }
                                                          }
                                                          if (through_4 >= 0i) {
                                                            pair_3 = shapes[1u] + (2i * through_4);  // City.java:380
                                                            v7735 = left_8 == 0i;  // City.java:381
                                                            if (v7735) {
                                                              v7736 = 1i;
                                                            } else {
                                                              v7736 = 0i;
                                                            }
                                                            now_15 = shapes[u32((pair_3 + v7736))];  // City.java:381
                                                            if (v7735) {
                                                              v7739 = 0i;
                                                            } else {
                                                              v7739 = 1i;
                                                            }
                                                            switch (0i) {
                                                            default: {
                                                              before_9 = shapes[u32((pair_3 + v7739))];  // City.java:382
                                                              if (!(go_15 == 0i)) {
                                                                if (!((tc_isnan(next_4) || tc_isnan(best_16)) || (next_4 >= best_16))) {
                                                                  go_16 = 1i;
                                                                  break;
                                                                }
                                                              }
                                                              go_16 = 0i;
                                                            }
                                                            }
                                                            go_17 = go_16;
                                                            a_49 = next_4;
                                                            wall_9 = through_4;
                                                            now_16 = now_15;
                                                            before_10 = before_9;
                                                          } else {
                                                            go_17 = 0i;
                                                            a_49 = a_46;
                                                            wall_9 = wall_8;
                                                            now_16 = now_14;
                                                            before_10 = before_8;
                                                          }
                                                          step_7 = step_7 + 1i;  // City.java:340
                                                          go_13 = go_17;
                                                          a_46 = a_49;
                                                          wall_8 = wall_9;
                                                          now_14 = now_16;
                                                          before_8 = before_10;
                                                          found_17 = found_19;
                                                        }
                                                      }
                                                    }
                                                  }
                                                  best_17 = tc_fmin(best_16, found_20);  // City.java:556
                                                }
                                                }
                                                layer_5 = layer_5 + 1i;  // City.java:554
                                                best_16 = best_17;
                                              }
                                            }
                                          }
                                        }
                                      }
                                      t_12 = t_11 + out_4;  // City.java:576
                                      state_12 = state_11;
                                      found_22 = found_21;
                                      jump = 12i; break;
                                    }
                                  }
                                }
                              }
                            }
                          }
                          }
                          if (jump == 12i) {
                            jump = 0i;
                            break;
                          }
                          state_12 = 2i;
                          t_12 = t_11;
                          found_22 = found_16;
                        }
                        }
                        i_13 = i_13 + 1i;  // City.java:530
                        state_10 = state_12;
                        t_11 = t_12;
                        found_16 = found_22;
                      }
                    }
                  }
                  if (state_10 != 1i) {
                    v6501 = -t_11;
                  } else {
                    v6501 = tc_fmax(found_16, 0.001f);
                  }
                  if ((tc_isnan(v6501) || tc_isnan(0.0f)) || (v6501 <= 0.0f)) {
                    sun_9 = sun_8;
                  } else {
                    sun_9 = 0.0f;
                  }
                }
              }
            }
            if (near_1 != 1i) {
              dim = 1.0f;
            } else {
              if (kind_2 == 4i) {
                dim = 1.0f;
              } else {
                switch (0i) {
                default: {
                  v3140 = kind_2 != 0i;  // City.java:1334
                  if (!v3140) {
                    if (!(k0_2 < 0i)) {
                      away_1 = 7.0f;
                      break;
                    }
                  }
                  if (v3140) {
                    if ((tc_isnan(wallish_2) || tc_isnan(0.0f)) || (wallish_2 <= 0.0f)) {
                      away_1 = 8.0f;
                    } else {
                      away_1 = 2.5f + (0.8f * (z_6 - floor_10));
                    }
                  } else {
                    gx_39 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * (x_6 + 1500.0f)) - 0.5f));  // City.java:200
                    gy_39 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * (1500.0f - y_6)) - 0.5f));  // City.java:201
                    ix_56 = tc_f2i(gx_39);  // City.java:202
                    iy_56 = tc_f2i(gy_39);  // City.java:203
                    fx_73 = gx_39 - f32(ix_56);  // City.java:204
                    fy_73 = gy_39 - f32(iy_56);  // City.java:205
                    iy_off_26 = iy_56 * 6000i;  // City.java:206
                    at_65 = (108000000i + iy_off_26) + ix_56;  // City.java:206
                    v3164 = 1.0f - fx_73;  // City.java:207
                    a_52 = (f32(photo[u32(at_65)] & 255i) * v3164) + (f32(photo[u32((at_65 + 1i))] & 255i) * fx_73);  // City.java:207
                    b_58 = (f32(photo[u32((at_65 + 6000i))] & 255i) * v3164) + (f32(photo[u32(((at_65 + 6000i) + 1i))] & 255i) * fx_73);  // City.java:208
                    v3184 = 1.0f - fy_73;  // City.java:209
                    k_20 = 0i;
                    d_9 = (((a_52 * v3184) + (b_58 * fy_73)) - 128.0f) * 0.0625f;
                    loop {
                      if (k_20 >= 5i) {
                        break;
                      } else {
                        if ((tc_isnan(view[u32((t0 + k_20))]) || tc_isnan(0.0f)) || (view[u32((t0 + k_20))] <= 0.0f)) {
                          d_10 = d_9;
                        } else {
                          v6508 = k_20 >= 3i;  // City.java:214
                          if (v6508) {
                            v7931 = 144000000i;
                          } else {
                            v7931 = 72000000i;
                          }
                          if (v6508) {
                            v7935 = 8i * (k_20 - 3i);
                          } else {
                            v7935 = 8i * k_20;
                          }
                          at_66 = (v7931 + iy_off_26) + ix_56;  // City.java:206
                          a_53 = (f32((photo[u32(at_66)] >> (u32(v7935) & 31u)) & 255i) * v3164) + (f32((photo[u32((at_66 + 1i))] >> (u32(v7935) & 31u)) & 255i) * fx_73);  // City.java:207
                          b_59 = (f32((photo[u32((at_66 + 6000i))] >> (u32(v7935) & 31u)) & 255i) * v3164) + (f32((photo[u32(((at_66 + 6000i) + 1i))] >> (u32(v7935) & 31u)) & 255i) * fx_73);  // City.java:208
                          d_10 = tc_fmin(d_9, (((a_53 * v3184) + (b_59 * fy_73)) - 128.0f) * 0.0625f);  // City.java:222
                        }
                        k_20 = k_20 + 1i;  // City.java:220
                        d_9 = d_10;
                      }
                    }
                    if ((tc_isnan(view[u32((t0 + 6i))]) || tc_isnan(0.0f)) || (view[u32((t0 + 6i))] <= 0.0f)) {
                      d_12 = d_9;
                    } else {
                      at_67 = (72000000i + iy_off_26) + ix_56;  // City.java:206
                      a_54 = (f32((photo[u32(at_67)] >> 24u) & 255i) * v3164) + (f32((photo[u32((at_67 + 1i))] >> 24u) & 255i) * fx_73);  // City.java:207
                      b_60 = (f32((photo[u32((at_67 + 6000i))] >> 24u) & 255i) * v3164) + (f32((photo[u32(((at_67 + 6000i) + 1i))] >> 24u) & 255i) * fx_73);  // City.java:208
                      d_11 = tc_fmin(d_9, (((a_54 * v3184) + (b_60 * fy_73)) - 128.0f) * 0.0625f);  // City.java:226
                      a_55 = (f32((photo[u32(at_65)] >> 16u) & 255i) * v3164) + (f32((photo[u32((at_65 + 1i))] >> 16u) & 255i) * fx_73);  // City.java:207
                      b_61 = (f32((photo[u32((at_65 + 6000i))] >> 16u) & 255i) * v3164) + (f32((photo[u32(((at_65 + 6000i) + 1i))] >> 16u) & 255i) * fx_73);  // City.java:208
                      d_12 = tc_fmin(d_11, (((a_55 * v3184) + (b_61 * fy_73)) - 128.0f) * 0.0625f);  // City.java:227
                    }
                    if ((tc_isnan(view[u32((t0 + 7i))]) || tc_isnan(0.0f)) || (view[u32((t0 + 7i))] <= 0.0f)) {
                      d_13 = d_12;
                    } else {
                      a_56 = (f32((photo[u32(at_65)] >> 8u) & 255i) * v3164) + (f32((photo[u32((at_65 + 1i))] >> 8u) & 255i) * fx_73);  // City.java:207
                      b_62 = (f32((photo[u32((at_65 + 6000i))] >> 8u) & 255i) * v3164) + (f32((photo[u32(((at_65 + 6000i) + 1i))] >> 8u) & 255i) * fx_73);  // City.java:208
                      d_13 = tc_fmin(d_12, (((a_56 * v3184) + (b_62 * fy_73)) - 128.0f) * 0.0625f);  // City.java:230
                    }
                    away_1 = tc_fmax(0.0f, d_13);
                  }
                }
                }
                dim = 0.55f + (0.45f * tc_fmax(0.0f, tc_fmin(1.0f, away_1 / 7.0f)));  // City.java:1335
              }
            }
            sun_10 = sun_9 * ((1.35f * (1.0f + ((-0.14999998f) * (built * (1.0f - now_12))))) * v233);  // City.java:1338
            v3216 = (0.6f + (0.4f * nz_5)) * dim;  // City.java:1339
            v3221 = ((nx_14 * nx_14) + (ny_15 * ny_15)) + (nz_5 * nz_5);  // City.java:1339
            if ((tc_isnan(v3221) || tc_isnan(0.1f)) || (v3221 >= 0.1f)) {
              v3225 = 1.0f;
            } else {
              v3225 = 1.5f;
            }
            switch (0i) {
            default: {
              sky = v3216 * v3225;  // City.java:1339
              v3227 = 1.0f + (0.35f * leanZ_3);  // City.java:1340
              sky_1 = sky * (open_5 * v3227);  // City.java:1340
              haze = 1.0f - exp((-v696) / v268);  // City.java:1342
              v3232 = bounce != 0i;  // City.java:1343
              if (!v3232) {
                if (!v697) {
                  max_54 = tc_fmax(0.0f, tc_fmin(1.0f, (t_10 - 250.0f) / 250.0f));  // City.java:43
                  found_23 = real_1 * (1.0f - ((max_54 * max_54) * (3.0f - (2.0f * max_54))));
                  break;
                }
              }
              found_23 = 0.0f;
            }
            }
            if ((tc_isnan(found_23) || tc_isnan(0.0f)) || (found_23 <= 0.0f)) {
              sky_2 = sky_1;
              matteR_1 = matteR;
              matteG_1 = matteG;
              matteB_1 = matteB;
              faces_1 = faces;
            } else {
              gives = ((((found_23 * (1.0f - haze)) * (1.0f - mirror_4)) * open_5) * v3227) * v270;  // City.java:1345
              matteR_1 = (r_13 * gives) * v273;  // City.java:1346
              matteG_1 = (g_9 * gives) * v276;  // City.java:1347
              matteB_1 = (b_51 * gives) * v279;  // City.java:1348
              sky_2 = sky_1 * (1.0f - found_23);  // City.java:1349
              long1_ = inverseSqrt(tc_fmax(1.0e-6f, v3221));  // City.java:1350
              faces_1 = ((f32(tc_f2i(127.5f + (127.0f * (nx_14 * long1_)))) * 65536.0f) + (f32(tc_f2i(127.5f + (127.0f * (ny_15 * long1_)))) * 256.0f)) + f32(tc_f2i(127.5f + (127.0f * (nz_5 * long1_))));
            }
            v3283 = (0.4f * sky_2) + (0.8f * sun_10);  // City.java:1353
            r_15 = r_13 * (v3283 + ((((0.36f * sky_2) + (1.45f * sun_10)) - v3283) * real_1));  // City.java:1353
            v3296 = (0.39f * sky_2) + (0.78f * sun_10);  // City.java:1354
            v3298 = 0.41f * sky_2;  // City.java:1354
            g_10 = g_9 * (v3296 + (((v3298 + (1.33f * sun_10)) - v3296) * real_1));  // City.java:1354
            v3307 = v3298 + (0.72f * sun_10);  // City.java:1355
            b_63 = b_51 * (v3307 + ((((0.52f * sky_2) + (1.12f * sun_10)) - v3307) * real_1));  // City.java:1355
            v3324 = ((v231 * real_1) * 1.1f) * exp((-tc_fmax(0.0f, z_6 - floor_10)) / 7.0f);  // City.java:1356
            if (v697) {
              v3325 = 0.0f;
            } else {
              v3325 = 1.0f;
            }
            lamp = v3324 * v3325;  // City.java:1356
            r_16 = (((r_15 * v270) * v273) + (r_15 * lamp)) + shine_3;  // City.java:1358
            g_11 = (((g_10 * v270) * v276) + ((g_10 * lamp) * 0.62f)) + (shine_3 * 0.62f);  // City.java:1359
            b_64 = (((b_63 * v270) * v279) + ((b_63 * lamp) * 0.3f)) + (shine_3 * 0.27f);  // City.java:1360
            v3347 = r_16 + ((hazeR - r_16) * haze);  // City.java:47
            v3350 = g_11 + ((hazeG - g_11) * haze);  // City.java:47
            v3353 = b_64 + ((hazeB - b_64) * haze);  // City.java:47
            if (v3232) {
              mirror_5 = mirror_4;
              r_17 = v3347;
              g_12 = v3350;
              b_65 = v3353;
              nx_15 = nx_14;
              ny_16 = ny_15;
              nz_6 = nz_5;
              matteR_2 = matteR_1;
              matteG_2 = matteG_1;
              matteB_2 = matteB_1;
              first_1 = first;
              faces_2 = faces_1;
            } else {
              first_1 = 1.0f / (t_10 * one);  // City.java:1365
              mirror_5 = mirror_4;
              r_17 = v3347;
              g_12 = v3350;
              b_65 = v3353;
              nx_15 = nx_14;
              ny_16 = ny_15;
              nz_6 = nz_5;
              matteR_2 = matteR_1;
              matteG_2 = matteG_1;
              matteB_2 = matteB_1;
              faces_2 = faces_1;
            }
          }
          keep = share * (1.0f - mirror_5);  // City.java:1368
          allR_1 = allR + (keep * r_17);  // City.java:1369
          allG_1 = allG + (keep * g_12);  // City.java:1370
          allB_1 = allB + (keep * b_65);  // City.java:1371
          share_1 = share * mirror_5;  // City.java:1372
          if ((tc_isnan(share_1) || tc_isnan(0.015f)) || (share_1 <= 0.015f)) {
            ox_2 = ox_1;
            oy_2 = oy_1;
            dx_6 = dx_2;
            dy_6 = dy_2;
            oz_2 = oz_1;
            dz_3 = dz_2;
            way_1 = way;
          } else {
            back = 2.0f * (((dx_2 * nx_15) + (dy_2 * ny_16)) + (dz_2 * nz_6));  // City.java:1374
            ox_2 = ox_1 + ((t_10 * dx_2) + (nx_15 * 0.06f));  // City.java:1375
            oy_2 = oy_1 + ((t_10 * dy_2) + (ny_16 * 0.06f));  // City.java:1376
            oz_2 = oz_1 + ((t_10 * dz_2) + (nz_6 * 0.06f));  // City.java:1377
            dx_6 = dx_2 - (back * nx_15);  // City.java:1378
            dy_6 = dy_2 - (back * ny_16);  // City.java:1379
            dz_3 = dz_2 - (back * nz_6);  // City.java:1380
            way_1 = way + t_10;  // City.java:1381
          }
          bounce = bounce + 1i;  // City.java:956
          share = share_1;
          ox_1 = ox_2;
          oy_1 = oy_2;
          dx_2 = dx_6;
          dy_2 = dy_6;
          oz_1 = oz_2;
          dz_2 = dz_3;
          way = way_1;
          allR = allR_1;
          allG = allG_1;
          allB = allB_1;
          matteR = matteR_2;
          matteG = matteG_2;
          matteB = matteB_2;
          first = first_1;
          faces = faces_2;
        }
      }
    }
    painted = view[17u];  // City.java:1385
    if ((tc_isnan(painted) || tc_isnan(0.0f)) || (painted <= 0.0f)) {
      allR_2 = allR;
      allG_2 = allG;
      allB_2 = allB;
      matteR_3 = matteR;
      matteG_3 = matteG;
      matteB_3 = matteB;
    } else {
      ax_11 = view[18u];  // City.java:1387
      ay_11 = view[19u];  // City.java:1388
      dx_7 = (view[9u] + (sx * view[3u])) + (sy * view[6u]);  // City.java:1389
      dy_7 = (view[10u] + (sx * view[4u])) + (sy * view[7u]);  // City.java:1390
      dz_4 = (view[11u] + (sx * view[5u])) + (sy * view[8u]);  // City.java:1391
      toward_1 = (dx_7 * ax_11) + (dy_7 * ay_11);  // City.java:1392
      if ((tc_isnan(toward_1) || tc_isnan(0.01f)) || (toward_1 <= 0.01f)) {
        allR_2 = allR;
        allG_2 = allG;
        allB_2 = allB;
        matteR_3 = matteR;
        matteG_3 = matteG;
        matteB_3 = matteB;
      } else {
        u_14 = 1200.0f + ((view[20u] * ((dx_7 * ay_11) - (dy_7 * ax_11))) / toward_1);  // City.java:1394
        v_17 = view[21u] - ((view[20u] * dz_4) / toward_1);  // City.java:1395
        if ((tc_isnan(u_14) || tc_isnan(0.0f)) || (u_14 <= 0.0f)) {
          allR_2 = allR;
          allG_2 = allG;
          allB_2 = allB;
          matteR_3 = matteR;
          matteG_3 = matteG;
          matteB_3 = matteB;
        } else {
          if ((tc_isnan(v_17) || tc_isnan(0.0f)) || (v_17 <= 0.0f)) {
            allR_2 = allR;
            allG_2 = allG;
            allB_2 = allB;
            matteR_3 = matteR;
            matteG_3 = matteG;
            matteB_3 = matteB;
          } else {
            if ((tc_isnan(u_14) || tc_isnan(2400.0f)) || (u_14 >= 2400.0f)) {
              allR_2 = allR;
              allG_2 = allG;
              allB_2 = allB;
              matteR_3 = matteR;
              matteG_3 = matteG;
              matteB_3 = matteB;
            } else {
              if ((tc_isnan(v_17) || tc_isnan(1538.0f)) || (v_17 >= 1538.0f)) {
                allR_2 = allR;
                allG_2 = allG;
                allB_2 = allB;
                matteR_3 = matteR;
                matteG_3 = matteG;
                matteB_3 = matteB;
              } else {
                gx_40 = tc_fmax(0.0f, tc_fmin(2398.99f, u_14 - 0.5f));  // City.java:635
                gy_40 = tc_fmax(0.0f, tc_fmin(1536.99f, v_17 - 0.5f));  // City.java:636
                ix_57 = tc_f2i(gx_40);  // City.java:637
                iy_57 = tc_f2i(gy_40);  // City.java:638
                fx_74 = gx_40 - f32(ix_57);  // City.java:639
                fy_74 = gy_40 - f32(iy_57);  // City.java:640
                at_68 = (iy_57 * 2400i) + ix_57;  // City.java:641
                v3446 = 1.0f - fx_74;  // City.java:642
                a_57 = (f32((sheet[u32(at_68)] >> 16u) & 255i) * v3446) + (f32((sheet[u32((at_68 + 1i))] >> 16u) & 255i) * fx_74);  // City.java:642
                b_66 = (f32((sheet[u32((at_68 + 2400i))] >> 16u) & 255i) * v3446) + (f32((sheet[u32(((at_68 + 2400i) + 1i))] >> 16u) & 255i) * fx_74);  // City.java:643
                v3469 = 1.0f - fy_74;  // City.java:644
                v3474 = ((a_57 * v3469) + (b_66 * fy_74)) / 255.0f;  // City.java:644
                a_58 = (f32((sheet[u32(at_68)] >> 8u) & 255i) * v3446) + (f32((sheet[u32((at_68 + 1i))] >> 8u) & 255i) * fx_74);  // City.java:642
                b_67 = (f32((sheet[u32((at_68 + 2400i))] >> 8u) & 255i) * v3446) + (f32((sheet[u32(((at_68 + 2400i) + 1i))] >> 8u) & 255i) * fx_74);  // City.java:643
                v3498 = ((a_58 * v3469) + (b_67 * fy_74)) / 255.0f;  // City.java:644
                a_59 = (f32(sheet[u32(at_68)] & 255i) * v3446) + (f32(sheet[u32((at_68 + 1i))] & 255i) * fx_74);  // City.java:642
                b_68 = (f32(sheet[u32((at_68 + 2400i))] & 255i) * v3446) + (f32(sheet[u32(((at_68 + 2400i) + 1i))] & 255i) * fx_74);  // City.java:643
                v3518 = ((a_59 * v3469) + (b_68 * fy_74)) / 255.0f;  // City.java:644
                v3519 = 1.0f - painted;  // City.java:1400
                matteR_3 = matteR * v3519;  // City.java:1400
                matteG_3 = matteG * v3519;  // City.java:1401
                matteB_3 = matteB * v3519;  // City.java:1402
                allR_2 = allR + (((v3474 * v3474) - allR) * painted);
                allG_2 = allG + (((v3498 * v3498) - allG) * painted);
                allB_2 = allB + (((v3518 * v3518) - allB) * painted);
              }
            }
          }
        }
      }
    }
    if (v134) {
      allR_3 = allR_2;
      allG_3 = allG_2;
      allB_3 = allB_2;
      first_3 = first;
      matteR_5 = matteR_3;
      matteG_5 = matteG_3;
      matteB_5 = matteB_3;
    } else {
      v3545 = tc_fmax(0.0f, tc_fmin(1.0f, ((rim - (-2.0f)) / 1.5f) + 0.5f)) * tc_fmax(0.0f, tc_fmin(1.0f, ((2.0f - rim) / 1.5f) + 0.5f));  // City.java:673
      v3548 = allR_2 + ((1.0f - allR_2) * v3545);  // City.java:47
      v3551 = allG_2 + ((0.95f - allG_2) * v3545);  // City.java:47
      v3555 = allB_2 + ((0.85f - allB_2) * v3545);  // City.java:47
      v3556 = 1.0f - v3545;  // City.java:1414
      matteR_4 = matteR_3 * v3556;  // City.java:1414
      matteG_4 = matteG_3 * v3556;  // City.java:1415
      matteB_4 = matteB_3 * v3556;  // City.java:1416
      if ((tc_isnan(v3545) || tc_isnan(0.0f)) || (v3545 <= 0.0f)) {
        first_2 = first;
      } else {
        first_2 = -1.0f;
      }
      allR_3 = v3548;
      allG_3 = v3551;
      allB_3 = v3555;
      first_3 = first_2;
      matteR_5 = matteR_4;
      matteG_5 = matteG_4;
      matteB_5 = matteB_4;
    }
    light[u32((3i * id))] = allR_3;  // City.java:1419
    light[u32(((3i * id) + 1i))] = allG_3;  // City.java:1420
    light[u32(((3i * id) + 2i))] = allB_3;  // City.java:1421
    depth[u32(id)] = first_3;  // City.java:1422
    matte[u32((4i * id))] = matteR_5;  // City.java:1423
    matte[u32(((4i * id) + 1i))] = matteG_5;  // City.java:1424
    matte[u32(((4i * id) + 2i))] = matteB_5;  // City.java:1425
    matte[u32(((4i * id) + 3i))] = faces;  // City.java:1426
  }
}
