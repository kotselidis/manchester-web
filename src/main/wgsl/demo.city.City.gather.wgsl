// 45e1e8eb4e554d6e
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
@group(0) @binding(10) var<storage, read_write> depth: array<f32>;
@group(0) @binding(11) var<storage, read_write> matte: array<f32>;
@group(0) @binding(12) var<storage, read_write> glow: array<f32>;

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

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn City_gather(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var turn: i32;
  var all: i32;
  var wide: i32;
  var tall: i32;
  var square: i32;
  var v10: i32;
  var v11: i32;
  var v13: i32;
  var v14: i32;
  var v17: i32;
  var v18: i32;
  var v21: i32;
  var id: i32;
  var frame: i32;
  var v27: i32;
  var px: i32;
  var v31: i32;
  var py: i32;
  var full: i32;
  var near: f32;
  var faces: f32;
  var v621: i32;
  var to: i32;
  var v625: i32;
  var v626: i32;
  var turnOf: i32;
  var focal: f32;
  var v51: f32;
  var sx: f32;
  var v67: f32;
  var sy: f32;
  var x: f32;
  var y: f32;
  var z: f32;
  var v122: i32;
  var v129: f32;
  var v134: f32;
  var v138: f32;
  var lens: i32;
  var rim: f32;
  var t0: i32;
  var day: f32;
  var night: f32;
  var i: i32;
  var k: i32;
  var v180: bool;
  var v635: f32;
  var v643: f32;
  var k_1: i32;
  var k_2: i32;
  var ax0: f32;
  var ay0: f32;
  var az0: f32;
  var ahead: f32;
  var lastWide: i32;
  var lastTall: i32;
  var was: f32;
  var qx: f32;
  var qy: f32;
  var ix: i32;
  var iy: i32;
  var v648: i32;
  var v649: i32;
  var i_1: i32;
  var sum: f32;
  var oldR: f32;
  var oldG: f32;
  var oldB: f32;
  var oldMany: f32;
  var ax: i32;
  var ay: i32;
  var at: i32;
  var same: f32;
  var other: f32;
  var v326: i32;
  var turned: f32;
  var sum_1: f32;
  var oldR_1: f32;
  var oldG_1: f32;
  var oldB_1: f32;
  var oldMany_1: f32;
  var many: f32;
  var keepR: f32;
  var keepG: f32;
  var keepB: f32;
  var v381: i32;
  var h: i32;
  var h_1: i32;
  var v401: f32;
  var v403: f32;
  var turnA: f32;
  var h_2: i32;
  var h_3: i32;
  var v423: f32;
  var up: f32;
  var round_: f32;
  var dx: f32;
  var dy: f32;
  var dz: f32;
  var one: f32;
  var dx_1: f32;
  var dy_1: f32;
  var dz_1: f32;
  var lift: f32;
  var v444: f32;
  var v445: f32;
  var v446: f32;
  var v447: f32;
  var v448: f32;
  var v449: f32;
  var v452: bool;
  var world: i32;
  var cells: i32;
  var smalls: i32;
  var bigs: i32;
  var here: i32;
  var reach: f32;
  var most: f32;
  var v1415: bool;
  var v2029: f32;
  var v1636: f32;
  var v2143: f32;
  var v2024: f32;
  var left: f32;
  var up_1: f32;
  var wide_1: f32;
  var ey: f32;
  var v1424: f32;
  var v1425: f32;
  var v1426: bool;
  var v1427: bool;
  var v1429: bool;
  var v1430: bool;
  var v1431: bool;
  var v1438: bool;
  var i_2: i32;
  var state: i32;
  var t: f32;
  var found: f32;
  var x_1: f32;
  var y_1: f32;
  var z_1: f32;
  var bx: f32;
  var by: f32;
  var tx: f32;
  var ty: f32;
  var v1652: f32;
  var low: f32;
  var v1655: i32;
  var v1657: i32;
  var v1660: i32;
  var v1661: i32;
  var bx_1: f32;
  var by_1: f32;
  var tx_1: f32;
  var ty_1: f32;
  var v1680: f32;
  var low_1: f32;
  var v1683: i32;
  var v1686: i32;
  var floor_: f32;
  var floor_1: f32;
  var tx_2: f32;
  var ty_2: f32;
  var v1705: f32;
  var v1707: f32;
  var low_2: f32;
  var cell: i32;
  var gx: f32;
  var gy: f32;
  var ix_1: i32;
  var iy_1: i32;
  var fx: f32;
  var fy: f32;
  var at_1: i32;
  var v1484: f32;
  var a: f32;
  var gx_1: f32;
  var gy_1: f32;
  var ix_2: i32;
  var iy_2: i32;
  var fx_1: f32;
  var fy_1: f32;
  var at_2: i32;
  var v1518: f32;
  var b: f32;
  var best: f32;
  var best_1: f32;
  var layer: i32;
  var v1546: f32;
  var layer_1: i32;
  var best_2: f32;
  var v1547: i32;
  var v1726: i32;
  var what: i32;
  var v1728: bool;
  var what_1: i32;
  var at_3: i32;
  var many_1: i32;
  var v2044: i32;
  var mx: f32;
  var v2047: i32;
  var my: f32;
  var dx_2: f32;
  var dy_2: f32;
  var v2050: i32;
  var i_3: i32;
  var last: f32;
  var is: i32;
  var wall: i32;
  var w: i32;
  var ax_1: f32;
  var ay_1: f32;
  var bx_2: f32;
  var by_2: f32;
  var turn_1: f32;
  var v2068: f32;
  var v2070: f32;
  var s: f32;
  var along: f32;
  var v2082: i32;
  var v2084: i32;
  var last_1: f32;
  var is_1: i32;
  var is_2: i32;
  var now: i32;
  var at_4: i32;
  var many_2: i32;
  var v1736: i32;
  var v1737: bool;
  var v1738: bool;
  var v1739: bool;
  var v1740: bool;
  var v1741: bool;
  var step_: i32;
  var go: i32;
  var a_1: f32;
  var wall_1: i32;
  var now_1: i32;
  var before: i32;
  var found_1: f32;
  var i_4: i32;
  var next: f32;
  var through: i32;
  var left_1: i32;
  var one_1: i32;
  var w_1: i32;
  var ax_2: f32;
  var ay_2: f32;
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
  var max_: f32;
  var v1806: f32;
  var year: f32;
  var step_1: f32;
  var came: f32;
  var v2090: f32;
  var max_1: f32;
  var v2101: f32;
  var max_2: f32;
  var v2111: f32;
  var max_3: f32;
  var is_3: f32;
  var x_2: f32;
  var y_2: f32;
  var z_2: f32;
  var steep: f32;
  var v2150: i32;
  var k_3: i32;
  var b_1: f32;
  var a_2: f32;
  var steep_1: f32;
  var forms_val: f32;
  var cos_: f32;
  var sin_: f32;
  var u: f32;
  var v: f32;
  var v2175: f32;
  var v2179: f32;
  var forms_val_1: f32;
  var v2183: f32;
  var v2186: f32;
  var h_4: f32;
  var above: f32;
  var steep_2: f32;
  var h_5: f32;
  var cos_1: f32;
  var sin_1: f32;
  var u_1: f32;
  var v_1: f32;
  var v2205: f32;
  var v2210: f32;
  var v2212: f32;
  var v2215: f32;
  var v2218: f32;
  var h_6: f32;
  var rise: f32;
  var b_2: f32;
  var b_3: f32;
  var a_3: f32;
  var v2137: f32;
  var v1829: f32;
  var found_2: f32;
  var go_1: i32;
  var go_2: i32;
  var found_3: f32;
  var pair: i32;
  var v1835: bool;
  var v1836: i32;
  var now_2: i32;
  var v1839: i32;
  var before_1: i32;
  var go_3: i32;
  var go_4: i32;
  var a_4: f32;
  var wall_2: i32;
  var now_3: i32;
  var before_2: i32;
  var found_4: f32;
  var best_3: f32;
  var thing: i32;
  var j: i32;
  var best_4: f32;
  var s_2: f32;
  var v1572: i32;
  var v1574: f32;
  var v1576: f32;
  var v1580: f32;
  var v1581: bool;
  var from_: i32;
  var thing_1: i32;
  var gx_2: f32;
  var gy_2: f32;
  var ix_3: i32;
  var iy_3: i32;
  var fx_2: f32;
  var fy_2: f32;
  var at_5: i32;
  var v1867: f32;
  var a_5: f32;
  var b_4: f32;
  var v1891: f32;
  var max_4: f32;
  var v1908: f32;
  var high_1: f32;
  var gx_3: f32;
  var gy_3: f32;
  var ix_4: i32;
  var iy_4: i32;
  var fx_3: f32;
  var fy_3: f32;
  var at_6: i32;
  var v1929: f32;
  var a_6: f32;
  var b_5: f32;
  var d: f32;
  var round_1: f32;
  var is_4: i32;
  var h_7: i32;
  var h_8: i32;
  var h_9: i32;
  var h_10: i32;
  var is_5: i32;
  var is_6: i32;
  var best_5: f32;
  var best_6: f32;
  var out: f32;
  var state_1: i32;
  var found_5: f32;
  var state_2: i32;
  var t_1: f32;
  var found_6: f32;
  var v1587: f32;
  var smoke: f32;
  var v1591: f32;
  var v1594: f32;
  var v1598: f32;
  var toward: f32;
  var bright: f32;
  var met: i32;
  var wall_3: i32;
  var x_3: f32;
  var y_3: f32;
  var z_3: f32;
  var v485: bool;
  var layer_2: i32;
  var v487: i32;
  var r0: i32;
  var plot: f32;
  var v497: i32;
  var forms_val_2: f32;
  var two: i32;
  var v651: f32;
  var six: i32;
  var is_7: i32;
  var v661: bool;
  var is_8: i32;
  var is_9: i32;
  var is_10: i32;
  var skin: i32;
  var cr: f32;
  var cg: f32;
  var cb: f32;
  var w_2: i32;
  var bx_4: f32;
  var by_4: f32;
  var one_2: f32;
  var hx: f32;
  var hy: f32;
  var hx_1: f32;
  var hy_1: f32;
  var hz: f32;
  var cr_1: f32;
  var cg_1: f32;
  var cb_1: f32;
  var sun: f32;
  var v568: f32;
  var v570: f32;
  var v574: f32;
  var view_val: f32;
  var view_val_1: f32;
  var view_val_2: f32;
  var world_1: i32;
  var cells_1: i32;
  var smalls_1: i32;
  var bigs_1: i32;
  var here_1: i32;
  var reach_1: f32;
  var most_1: f32;
  var v1235: f32;
  var v843: f32;
  var v1349: f32;
  var v1230: f32;
  var left_4: f32;
  var up_2: f32;
  var wide_2: f32;
  var ey_1: f32;
  var v691: f32;
  var v692: f32;
  var v693: bool;
  var v694: bool;
  var v695: bool;
  var v696: bool;
  var v697: bool;
  var v698: bool;
  var i_5: i32;
  var state_3: i32;
  var t_2: f32;
  var found_7: f32;
  var x_4: f32;
  var y_4: f32;
  var z_4: f32;
  var bx_5: f32;
  var by_5: f32;
  var tx_3: f32;
  var ty_3: f32;
  var v858: f32;
  var low_3: f32;
  var v861: i32;
  var v863: i32;
  var v866: i32;
  var v867: i32;
  var bx_6: f32;
  var by_6: f32;
  var tx_4: f32;
  var ty_4: f32;
  var v886: f32;
  var low_4: f32;
  var v889: i32;
  var v892: i32;
  var floor_2: f32;
  var floor_3: f32;
  var tx_5: f32;
  var ty_5: f32;
  var v911: f32;
  var v913: f32;
  var low_5: f32;
  var cell_1: i32;
  var gx_4: f32;
  var gy_4: f32;
  var ix_5: i32;
  var iy_5: i32;
  var fx_4: f32;
  var fy_4: f32;
  var at_7: i32;
  var v735: f32;
  var a_7: f32;
  var gx_5: f32;
  var gy_5: f32;
  var ix_6: i32;
  var iy_6: i32;
  var fx_5: f32;
  var fy_5: f32;
  var at_8: i32;
  var v769: f32;
  var b_6: f32;
  var best_7: f32;
  var best_8: f32;
  var layer_3: i32;
  var v797: f32;
  var layer_4: i32;
  var best_9: f32;
  var v798: i32;
  var v932: i32;
  var what_2: i32;
  var v934: bool;
  var what_3: i32;
  var at_9: i32;
  var many_3: i32;
  var v1250: i32;
  var mx_1: f32;
  var v1253: i32;
  var my_1: f32;
  var dx_3: f32;
  var dy_3: f32;
  var v1256: i32;
  var i_6: i32;
  var last_2: f32;
  var is_11: i32;
  var wall_4: i32;
  var w_3: i32;
  var ax_3: f32;
  var ay_3: f32;
  var bx_7: f32;
  var by_7: f32;
  var turn_3: f32;
  var v1274: f32;
  var v1276: f32;
  var s_3: f32;
  var along_2: f32;
  var v1288: i32;
  var v1290: i32;
  var last_3: f32;
  var is_12: i32;
  var is_13: i32;
  var now_4: i32;
  var at_10: i32;
  var many_4: i32;
  var v942: i32;
  var v943: bool;
  var v944: bool;
  var v945: bool;
  var v946: bool;
  var v947: bool;
  var step_2: i32;
  var go_5: i32;
  var a_8: f32;
  var wall_5: i32;
  var now_5: i32;
  var before_3: i32;
  var found_8: f32;
  var i_7: i32;
  var next_2: f32;
  var through_2: i32;
  var left_5: i32;
  var one_3: i32;
  var w_4: i32;
  var ax_4: f32;
  var ay_4: f32;
  var bx_8: f32;
  var by_8: f32;
  var turn_4: f32;
  var s_4: f32;
  var along_3: f32;
  var left_6: i32;
  var next_3: f32;
  var through_3: i32;
  var left_7: i32;
  var r_1: i32;
  var max_5: f32;
  var v1012: f32;
  var year_1: f32;
  var step_3: f32;
  var came_1: f32;
  var v1296: f32;
  var max_6: f32;
  var v1307: f32;
  var max_7: f32;
  var v1317: f32;
  var max_8: f32;
  var is_14: f32;
  var x_5: f32;
  var y_5: f32;
  var z_5: f32;
  var steep_3: f32;
  var v1356: i32;
  var k_4: i32;
  var b_7: f32;
  var a_9: f32;
  var steep_4: f32;
  var forms_val_3: f32;
  var cos_2: f32;
  var sin_2: f32;
  var u_2: f32;
  var v_2: f32;
  var v1381: f32;
  var v1385: f32;
  var forms_val_4: f32;
  var v1389: f32;
  var v1392: f32;
  var h_11: f32;
  var above_1: f32;
  var steep_5: f32;
  var h_12: f32;
  var cos_3: f32;
  var sin_3: f32;
  var u_3: f32;
  var v_3: f32;
  var v1615: f32;
  var v1620: f32;
  var v1622: f32;
  var v1625: f32;
  var v1628: f32;
  var h_13: f32;
  var rise_1: f32;
  var b_8: f32;
  var b_9: f32;
  var a_10: f32;
  var v1343: f32;
  var v1035: f32;
  var found_9: f32;
  var go_6: i32;
  var go_7: i32;
  var found_10: f32;
  var pair_1: i32;
  var v1041: bool;
  var v1042: i32;
  var now_6: i32;
  var v1045: i32;
  var before_4: i32;
  var go_8: i32;
  var go_9: i32;
  var a_11: f32;
  var wall_6: i32;
  var now_7: i32;
  var before_5: i32;
  var found_11: f32;
  var best_10: f32;
  var thing_2: i32;
  var j_1: i32;
  var best_11: f32;
  var s_5: f32;
  var v823: i32;
  var v825: f32;
  var v827: f32;
  var v831: f32;
  var v832: bool;
  var from_1: i32;
  var thing_3: i32;
  var gx_6: f32;
  var gy_6: f32;
  var ix_7: i32;
  var iy_7: i32;
  var fx_6: f32;
  var fy_6: f32;
  var at_11: i32;
  var v1073: f32;
  var a_12: f32;
  var b_10: f32;
  var v1097: f32;
  var max_9: f32;
  var v1114: f32;
  var high_2: f32;
  var gx_7: f32;
  var gy_7: f32;
  var ix_8: i32;
  var iy_8: i32;
  var fx_7: f32;
  var fy_7: f32;
  var at_12: i32;
  var v1135: f32;
  var a_13: f32;
  var b_11: f32;
  var d_1: f32;
  var round_2: f32;
  var is_15: i32;
  var h_14: i32;
  var h_15: i32;
  var h_16: i32;
  var h_17: i32;
  var is_16: i32;
  var is_17: i32;
  var best_12: f32;
  var best_13: f32;
  var out_1: f32;
  var state_4: i32;
  var found_12: f32;
  var state_5: i32;
  var t_3: f32;
  var found_13: f32;
  var v838: f32;
  var sun_1: f32;
  var sun_2: f32;
  var r_2: f32;
  var g: f32;
  var b_12: f32;
  var many_5: f32;
  var part: f32;
  var r_3: f32;
  var g_1: f32;
  var b_13: f32;
  var many_6: f32;
  var jump: i32 = 0i;
  turn = i32(tc_thread[0] + tc_args[0][3]);  // City.java:1451
  all = tc_f2i(view[33u]);  // City.java:1452
  wide = all / 2i;  // City.java:1453
  tall = tc_f2i(view[34u]) / 2i;  // City.java:1454
  square = turn / 16i;  // City.java:1455
  v10 = wide / 4i;  // City.java:1456
  v11 = square / v10;  // City.java:1456
  v13 = turn % 16i;  // City.java:1456
  v14 = v13 / 4i;  // City.java:1456
  v17 = wide / 4i;  // City.java:1456
  v18 = square % v17;  // City.java:1456
  v21 = turn % 4i;  // City.java:1456
  id = ((((v11 * 4i) + v14) * wide) + (v18 * 4i)) + v21;  // City.java:1456
  if (!(turn >= (wide * tall))) {
    frame = tc_f2i(view[98u]);  // City.java:1458
    v27 = id % wide;  // City.java:1459
    px = (v27 * 2i) + (frame & 1i);  // City.java:1459
    v31 = id / wide;  // City.java:1460
    py = (v31 * 2i) + ((frame >> 1u) & 1i);  // City.java:1460
    full = (py * all) + px;  // City.java:1461
    near = depth[u32(full)];  // City.java:1462
    faces = matte[u32(((4i * full) + 3i))];  // City.java:1463
    if ((tc_f2i(view[98u]) & 1i) != 0i) {
      v621 = 2721600i;
    } else {
      v621 = 0i;
    }
    to = (1360800i + v621) + (6i * id);  // City.java:1464
    v625 = id % wide;  // City.java:1469
    v626 = id / wide;  // City.java:1469
    if ((((v625 + v626) + frame) & 1i) != 0i) {
      turnOf = 0i;
    } else {
      turnOf = 1i;
    }
    switch (0i) {
    default: {
      if ((tc_isnan(near) || tc_isnan(0.0f)) || (near <= 0.0f)) {
        r_3 = 0.0f;
        g_1 = 0.0f;
        b_13 = 0.0f;
        many_6 = 0.0f;
      } else {
        if ((tc_isnan(faces) || tc_isnan(0.0f)) || (faces <= 0.0f)) {
          r_3 = 0.0f;
          g_1 = 0.0f;
          b_13 = 0.0f;
          many_6 = 0.0f;
        } else {
          focal = view[12u];  // City.java:1471
          v51 = f32(px);  // City.java:1472
          sx = (((v51 + 0.5f) + view[14u]) - (f32(all) * 0.5f)) / focal;  // City.java:1472
          v67 = f32(py);  // City.java:1473
          sy = (((((view[34u] * 0.5f) + view[13u]) - v67) - 0.5f) - view[15u]) / (focal * view[35u]);  // City.java:1473
          x = view[0u] + (((view[9u] + (sx * view[3u])) + (sy * view[6u])) / near);  // City.java:1474
          y = view[1u] + (((view[10u] + (sx * view[4u])) + (sy * view[7u])) / near);  // City.java:1475
          z = view[2u] + (((view[11u] + (sx * view[5u])) + (sy * view[8u])) / near);  // City.java:1476
          v122 = tc_f2i(faces);  // City.java:1436
          v129 = (f32((v122 >> 16u) & 255i) - 127.0f) / 127.0f;  // City.java:1436
          v134 = (f32((v122 >> 8u) & 255i) - 127.0f) / 127.0f;  // City.java:1436
          v138 = (f32(v122 & 255i) - 127.0f) / 127.0f;  // City.java:1436
          lens = tc_f2i(view[26u]);  // City.java:1480
          if (lens != 1i) {
            if (lens != 2i) {
              rim = 1.0f;
            } else {
              rim = sqrt(((v51 - view[27u]) * (v51 - view[27u])) + ((v67 - view[28u]) * (v67 - view[28u]))) - view[29u];  // City.java:1485
            }
          } else {
            rim = view[27u] - v51;  // City.java:1483
          }
          switch (0i) {
          default: {
            if (!(lens <= 0i)) {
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
            day = view[u32((t0 + 8i))];  // City.java:1488
            night = view[25u];  // City.java:1489
            if (!(abs(x) > 1498.0f)) {
              if ((tc_isnan(abs(y)) || tc_isnan(1498.0f)) || (abs(y) <= 1498.0f)) {
                k_2 = -1i;
                break;
              }
            }
            i = 0i;
            k = -1i;
            loop {
              if (i >= 3i) {
                k_2 = k;
                break;
              } else {
                v180 = i != 0i;  // City.java:462
                if (v180) {
                  if (i != 1i) {
                    v635 = 690.0f;
                  } else {
                    v635 = 2900.0f;
                  }
                } else {
                  v635 = -3147.0f;
                }
                switch (0i) {
                default: {
                  if (!((tc_isnan(abs(x - v635)) || tc_isnan(320.0f)) || (abs(x - v635) >= 320.0f))) {
                    if (v180) {
                      if (i != 1i) {
                        v643 = -1650.0f;
                      } else {
                        v643 = 320.0f;
                      }
                    } else {
                      v643 = -1915.0f;
                    }
                    if (!((tc_isnan(abs(y - v643)) || tc_isnan(320.0f)) || (abs(y - v643) >= 320.0f))) {
                      k_1 = i;
                      break;
                    }
                  }
                  k_1 = k;
                }
                }
                i = i + 1i;  // City.java:1492
                k = k_1;
              }
            }
          }
          }
          if ((tc_isnan(view[99u]) || tc_isnan(0.0f)) || (view[99u] <= 0.0f)) {
            many = 0.0f;
            keepR = 0.0f;
            keepG = 0.0f;
            keepB = 0.0f;
          } else {
            ax0 = (view[0u] + (((view[9u] + (sx * view[3u])) + (sy * view[6u])) / near)) - view[80u];  // City.java:1502
            ay0 = (view[1u] + (((view[10u] + (sx * view[4u])) + (sy * view[7u])) / near)) - view[81u];  // City.java:1503
            az0 = (view[2u] + (((view[11u] + (sx * view[5u])) + (sy * view[8u])) / near)) - view[82u];  // City.java:1504
            ahead = ((ax0 * view[89u]) + (ay0 * view[90u])) + (az0 * view[91u]);  // City.java:1505
            if ((tc_isnan(ahead) || tc_isnan(0.05f)) || (ahead <= 0.05f)) {
              many = 0.0f;
              keepR = 0.0f;
              keepG = 0.0f;
              keepB = 0.0f;
            } else {
              lastWide = tc_f2i(view[94u]) / 2i;  // City.java:1507
              lastTall = tc_f2i(view[95u]) / 2i;  // City.java:1508
              was = view[92u];  // City.java:1509
              qx = (0.5f * ((view[94u] * 0.5f) + ((was * (((ax0 * view[83u]) + (ay0 * view[84u])) + (az0 * view[85u]))) / ahead))) - 0.5f;  // City.java:1510
              qy = (0.5f * (((view[95u] * 0.5f) + view[93u]) - (((was * view[96u]) * (((ax0 * view[86u]) + (ay0 * view[87u])) + (az0 * view[88u]))) / ahead))) - 0.5f;  // City.java:1511
              ix = tc_f2i(floor(qx));  // City.java:1512
              iy = tc_f2i(floor(qy));  // City.java:1513
              if ((tc_f2i(view[98u]) & 1i) != 1i) {
                v648 = 2721600i;
              } else {
                v648 = 0i;
              }
              v649 = 1360800i + v648;  // City.java:1446
              i_1 = 0i;
              sum = 0.0f;
              oldR = 0.0f;
              oldG = 0.0f;
              oldB = 0.0f;
              oldMany = 0.0f;
              loop {
                if (i_1 >= 4i) {
                  break;
                } else {
                  ax = ix + (i_1 & 1i);  // City.java:1521
                  ay = iy + (i_1 >> 1u);  // City.java:1522
                  if (ax < 0i) {
                    sum_1 = sum;
                    oldR_1 = oldR;
                    oldG_1 = oldG;
                    oldB_1 = oldB;
                    oldMany_1 = oldMany;
                  } else {
                    if (ay < 0i) {
                      sum_1 = sum;
                      oldR_1 = oldR;
                      oldG_1 = oldG;
                      oldB_1 = oldB;
                      oldMany_1 = oldMany;
                    } else {
                      if (ax >= lastWide) {
                        sum_1 = sum;
                        oldR_1 = oldR;
                        oldG_1 = oldG;
                        oldB_1 = oldB;
                        oldMany_1 = oldMany;
                      } else {
                        if (ay >= lastTall) {
                          sum_1 = sum;
                          oldR_1 = oldR;
                          oldG_1 = oldG;
                          oldB_1 = oldB;
                          oldMany_1 = oldMany;
                        } else {
                          at = v649 + (6i * ((ay * lastWide) + ax));  // City.java:1524
                          same = ((1.0f - abs(qx - f32(ax))) * (1.0f - abs(qy - f32(ay)))) + 0.002f;  // City.java:1525
                          other = glow[u32((at + 5i))];  // City.java:1526
                          if ((tc_isnan(other) || tc_isnan(0.0f)) || (other <= 0.0f)) {
                            turned = 0.0f;
                          } else {
                            v326 = tc_f2i(other);  // City.java:1436
                            turned = ((((f32((v326 >> 16u) & 255i) - 127.0f) / 127.0f) * v129) + (((f32((v326 >> 8u) & 255i) - 127.0f) / 127.0f) * v134)) + (((f32(v326 & 255i) - 127.0f) / 127.0f) * v138);
                          }
                          if ((tc_isnan(glow[u32((at + 3i))]) || tc_isnan(0.0f)) || (glow[u32((at + 3i))] <= 0.0f)) {
                            sum_1 = sum;
                            oldR_1 = oldR;
                            oldG_1 = oldG;
                            oldB_1 = oldB;
                            oldMany_1 = oldMany;
                          } else {
                            if ((tc_isnan(turned) || tc_isnan(0.8f)) || (turned <= 0.8f)) {
                              sum_1 = sum;
                              oldR_1 = oldR;
                              oldG_1 = oldG;
                              oldB_1 = oldB;
                              oldMany_1 = oldMany;
                            } else {
                              if ((tc_isnan(abs((glow[u32((at + 4i))] * ahead) - 1.0f)) || tc_isnan(0.1f)) || (abs((glow[u32((at + 4i))] * ahead) - 1.0f) >= 0.1f)) {
                                sum_1 = sum;
                                oldR_1 = oldR;
                                oldG_1 = oldG;
                                oldB_1 = oldB;
                                oldMany_1 = oldMany;
                              } else {
                                sum_1 = sum + same;  // City.java:1529
                                oldR_1 = oldR + (same * glow[u32(at)]);  // City.java:1530
                                oldG_1 = oldG + (same * glow[u32((at + 1i))]);  // City.java:1531
                                oldB_1 = oldB + (same * glow[u32((at + 2i))]);  // City.java:1532
                                oldMany_1 = oldMany + (same * glow[u32((at + 3i))]);  // City.java:1533
                              }
                            }
                          }
                        }
                      }
                    }
                  }
                  i_1 = i_1 + 1i;  // City.java:1520
                  sum = sum_1;
                  oldR = oldR_1;
                  oldG = oldG_1;
                  oldB = oldB_1;
                  oldMany = oldMany_1;
                }
              }
              if ((tc_isnan(sum) || tc_isnan(0.01f)) || (sum <= 0.01f)) {
                many = 0.0f;
                keepR = 0.0f;
                keepG = 0.0f;
                keepB = 0.0f;
              } else {
                many = oldMany / sum;  // City.java:1538
                keepR = oldR / sum;  // City.java:1539
                keepG = oldG / sum;  // City.java:1540
                keepB = oldB / sum;  // City.java:1541
              }
            }
          }
          if (!(turnOf != 0i)) {
            if ((tc_isnan(many) || tc_isnan(4.0f)) || (many >= 4.0f)) {
              r_3 = keepR;
              g_1 = keepG;
              b_13 = keepB;
              many_6 = many;
              break;
            }
          }
          v381 = frame & 63i;  // City.java:1547
          h = ((px + (331i * v381)) * 374761393i) + ((py + 17i) * 668265263i);  // City.java:56
          h_1 = (h ^ bitcast<i32>(bitcast<u32>(h) >> 13u)) * 1274126177i;  // City.java:57
          v401 = f32(frame);  // City.java:1547
          v403 = (f32((h_1 ^ bitcast<i32>(bitcast<u32>(h_1) >> 16u)) & 65535i) * 1.5258789e-5f) + (0.618034f * v401);  // City.java:1547
          turnA = 6.2832f * (v403 - floor(v403));  // City.java:1547
          h_2 = ((px + 7919i) * 374761393i) + ((py + (293i * v381)) * 668265263i);  // City.java:56
          h_3 = (h_2 ^ bitcast<i32>(bitcast<u32>(h_2) >> 13u)) * 1274126177i;  // City.java:57
          v423 = (f32((h_3 ^ bitcast<i32>(bitcast<u32>(h_3) >> 16u)) & 65535i) * 1.5258789e-5f) + (0.754878f * v401);  // City.java:1548
          up = (1.98f * (v423 - floor(v423))) - 0.99f;  // City.java:1548
          round_ = sqrt(1.0f - (up * up));  // City.java:1549
          dx = v129 + (round_ * cos(turnA));  // City.java:1550
          dy = v134 + (round_ * sin(turnA));  // City.java:1551
          dz = v138 + up;  // City.java:1552
          one = inverseSqrt(tc_fmax(1.0e-6f, ((dx * dx) + (dy * dy)) + (dz * dz)));  // City.java:1553
          dx_1 = dx * one;  // City.java:1554
          dy_1 = dy * one;  // City.java:1555
          dz_1 = dz * one;  // City.java:1556
          lift = 0.1f + (0.001f / near);  // City.java:1557
          v444 = v129 * lift;  // City.java:1558
          v445 = x + v444;  // City.java:1558
          v446 = v134 * lift;  // City.java:1558
          v447 = y + v446;  // City.java:1558
          v448 = v138 * lift;  // City.java:1558
          v449 = z + v448;  // City.java:1558
          v452 = k_2 < 0i;  // City.java:514
          if (v452) {
            if (t0 != 40i) {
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
          if (v452) {
            here = 0i;
          } else {
            here = 9000000i;
          }
          if (v452) {
            reach = view[u32((t0 + 6i))];
          } else {
            reach = view[u32((t0 + 8i))];
          }
          if (v452) {
            most = view[101u];
          } else {
            most = 330.0f;
          }
          v1415 = k_2 >= 0i;  // City.java:471
          if (v1415) {
            if (k_2 != 0i) {
              if (k_2 != 1i) {
                v2029 = 690.0f;
              } else {
                v2029 = 2900.0f;
              }
            } else {
              v2029 = -3147.0f;
            }
            v1636 = (((v445 - v2029) + 320.0f) + 100.0f) + f32(k_2 * 700i);
          } else {
            v1636 = v445 + 1500.0f;
          }
          if (v1415) {
            if (k_2 != 0i) {
              if (k_2 != 1i) {
                v2143 = -1650.0f;
              } else {
                v2143 = 320.0f;
              }
            } else {
              v2143 = -1915.0f;
            }
            v2024 = ((v2143 + 320.0f) + 100.0f) - v447;
          } else {
            v2024 = 1500.0f - v447;
          }
          if (v1415) {
            left = 103.0f + f32(k_2 * 700i);
          } else {
            left = 1.0f;
          }
          if (v1415) {
            up_1 = 103.0f;
          } else {
            up_1 = 1.0f;
          }
          if (v1415) {
            wide_1 = 634.0f;
          } else {
            wide_1 = 2998.0f;
          }
          ey = -dy_1;  // City.java:526
          v1424 = left + wide_1;  // City.java:534
          v1425 = up_1 + wide_1;  // City.java:534
          v1426 = dz_1 >= 0.0f;  // City.java:534
          v1427 = (tc_isnan(dx_1) || tc_isnan(1.0e-6f)) || (dx_1 <= 1.0e-6f);  // City.java:494
          v1429 = (tc_isnan(dx_1) || tc_isnan((-1.0e-6f))) || (dx_1 >= (-1.0e-6f));  // City.java:494
          v1430 = (tc_isnan(ey) || tc_isnan(1.0e-6f)) || (ey <= 1.0e-6f);  // City.java:495
          v1431 = (tc_isnan(ey) || tc_isnan((-1.0e-6f))) || (ey >= (-1.0e-6f));  // City.java:495
          v1438 = (tc_isnan(reach) || tc_isnan(0.0f)) || (reach <= 0.0f);  // City.java:560
          i_2 = 0i;
          state = 0i;
          t = 0.03f;
          found = 0.0f;
          loop {
            if (i_2 >= 3000i) {
              break;
            } else {
              if (state != 0i) {
                break;
              } else {
                switch (0i) {
                default: {
                  switch (0i) {
                  default: {
                    x_1 = v1636 + (t * dx_1);  // City.java:531
                    y_1 = v2024 + (t * ey);  // City.java:532
                    z_1 = v449 + (t * dz_1);  // City.java:533
                    if (!(x_1 < left)) {
                      if (!(y_1 < up_1)) {
                        if (!(x_1 > v1424)) {
                          if (!(y_1 > v1425)) {
                            if (!((tc_isnan(z_1) || tc_isnan(most)) || (z_1 <= most))) {
                              if (v1426) {
                                break;
                              }
                            }
                            if ((tc_isnan(t) || tc_isnan(80.0f)) || (t <= 80.0f)) {
                              bx = floor(x_1 * 0.015625f) * 64.0f;  // City.java:492
                              by = floor(y_1 * 0.015625f) * 64.0f;  // City.java:493
                              if (v1427) {
                                if (v1429) {
                                  tx = 1.0e9f;
                                } else {
                                  tx = (bx - x_1) / dx_1;
                                }
                              } else {
                                tx = ((bx + 64.0f) - x_1) / dx_1;
                              }
                              if (v1430) {
                                if (v1431) {
                                  ty = 1.0e9f;
                                } else {
                                  ty = (by - y_1) / ey;
                                }
                              } else {
                                ty = ((by + 64.0f) - y_1) / ey;
                              }
                              v1652 = tc_fmax(0.0f, tc_fmin(tx, ty)) + 0.02f;  // City.java:496
                              low = tc_fmin(z_1, z_1 + (v1652 * dz_1));  // City.java:538
                              v1655 = tc_f2i(y_1);  // City.java:539
                              v1657 = v1655 / 64i;  // City.java:539
                              v1660 = tc_f2i(x_1);  // City.java:539
                              v1661 = v1660 / 64i;  // City.java:539
                              if ((tc_isnan(low) || tc_isnan(high[u32(((bigs + (v1657 * 47i)) + v1661))])) || (low > high[u32(((bigs + (v1657 * 47i)) + v1661))])) {
                                out = v1652;
                                state_1 = state;
                                found_5 = found;
                              } else {
                                bx_1 = floor(x_1 * 0.125f) * 8.0f;  // City.java:492
                                by_1 = floor(y_1 * 0.125f) * 8.0f;  // City.java:493
                                if (v1427) {
                                  if (v1429) {
                                    tx_1 = 1.0e9f;
                                  } else {
                                    tx_1 = (bx_1 - x_1) / dx_1;
                                  }
                                } else {
                                  tx_1 = ((bx_1 + 8.0f) - x_1) / dx_1;
                                }
                                if (v1430) {
                                  if (v1431) {
                                    ty_1 = 1.0e9f;
                                  } else {
                                    ty_1 = (by_1 - y_1) / ey;
                                  }
                                } else {
                                  ty_1 = ((by_1 + 8.0f) - y_1) / ey;
                                }
                                v1680 = tc_fmax(0.0f, tc_fmin(tx_1, ty_1)) + 0.02f;  // City.java:496
                                low_1 = tc_fmin(z_1, z_1 + (v1680 * dz_1));  // City.java:541
                                v1683 = v1655 / 8i;  // City.java:542
                                v1686 = v1660 / 8i;  // City.java:542
                                if ((tc_isnan(low_1) || tc_isnan(high[u32(((smalls + (v1683 * 375i)) + v1686))])) || (low_1 > high[u32(((smalls + (v1683 * 375i)) + v1686))])) {
                                  out = v1680;
                                  state_1 = state;
                                  found_5 = found;
                                } else {
                                  floor_ = floor(x_1);  // City.java:492
                                  floor_1 = floor(y_1);  // City.java:493
                                  if (v1427) {
                                    if (v1429) {
                                      tx_2 = 1.0e9f;
                                    } else {
                                      tx_2 = (floor_ - x_1) / dx_1;
                                    }
                                  } else {
                                    tx_2 = ((floor_ + 1.0f) - x_1) / dx_1;
                                  }
                                  if (v1430) {
                                    if (v1431) {
                                      ty_2 = 1.0e9f;
                                    } else {
                                      ty_2 = (floor_1 - y_1) / ey;
                                    }
                                  } else {
                                    ty_2 = ((floor_1 + 1.0f) - y_1) / ey;
                                  }
                                  v1705 = tc_fmax(0.0f, tc_fmin(tx_2, ty_2)) + 0.02f;  // City.java:496
                                  v1707 = z_1 + (v1705 * dz_1);  // City.java:544
                                  low_2 = tc_fmin(z_1, v1707);  // City.java:544
                                  cell = (v1655 * 3000i) + v1660;  // City.java:545
                                  if ((tc_isnan(low_2) || tc_isnan((high[u32((cells + cell))] + 0.3f))) || (low_2 > (high[u32((cells + cell))] + 0.3f))) {
                                    out = v1705;
                                    state_1 = state;
                                    found_5 = found;
                                  } else {
                                    switch (0i) {
                                    default: {
                                      gx = tc_fmax(0.0f, tc_fmin(2998.99f, x_1 - 0.5f));  // City.java:174
                                      gy = tc_fmax(0.0f, tc_fmin(2998.99f, y_1 - 0.5f));  // City.java:175
                                      ix_1 = tc_f2i(gx);  // City.java:176
                                      iy_1 = tc_f2i(gy);  // City.java:177
                                      fx = gx - f32(ix_1);  // City.java:178
                                      fy = gy - f32(iy_1);  // City.java:179
                                      at_1 = (here + (iy_1 * 3000i)) + ix_1;  // City.java:180
                                      v1484 = 1.0f - fx;  // City.java:181
                                      a = z_1 - ((((ground[u32(at_1)] * v1484) + (ground[u32((at_1 + 1i))] * fx)) * (1.0f - fy)) + (((ground[u32((at_1 + 3000i))] * v1484) + (ground[u32(((at_1 + 3000i) + 1i))] * fx)) * fy));  // City.java:548
                                      gx_1 = tc_fmax(0.0f, tc_fmin(2998.99f, (x_1 + (v1705 * dx_1)) - 0.5f));  // City.java:174
                                      gy_1 = tc_fmax(0.0f, tc_fmin(2998.99f, (y_1 + (v1705 * ey)) - 0.5f));  // City.java:175
                                      ix_2 = tc_f2i(gx_1);  // City.java:176
                                      iy_2 = tc_f2i(gy_1);  // City.java:177
                                      fx_1 = gx_1 - f32(ix_2);  // City.java:178
                                      fy_1 = gy_1 - f32(iy_2);  // City.java:179
                                      at_2 = (here + (iy_2 * 3000i)) + ix_2;  // City.java:180
                                      v1518 = 1.0f - fx_1;  // City.java:181
                                      b = v1707 - ((((ground[u32(at_2)] * v1518) + (ground[u32((at_2 + 1i))] * fx_1)) * (1.0f - fy_1)) + (((ground[u32((at_2 + 3000i))] * v1518) + (ground[u32(((at_2 + 3000i) + 1i))] * fx_1)) * fy_1));  // City.java:549
                                      if (!(a <= 0.0f)) {
                                        if ((tc_isnan(b) || tc_isnan(0.0f)) || (b > 0.0f)) {
                                          best_1 = 1.0e9f;
                                          break;
                                        }
                                      }
                                      if ((tc_isnan(a) || tc_isnan(0.0f)) || (a > 0.0f)) {
                                        best = t + ((v1705 * a) / (a - b));
                                      } else {
                                        best = t;
                                      }
                                      glow[u32((3i * id))] = (-1.0f);  // City.java:552
                                      best_1 = best;
                                    }
                                    }
                                    if (v1415) {
                                      layer = 8i;
                                    } else {
                                      layer = 0i;
                                    }
                                    v1546 = t + v1705;  // City.java:556
                                    layer_1 = layer;
                                    best_2 = best_1;
                                    loop {
                                      if (v1415) {
                                        v1547 = 9i;
                                      } else {
                                        v1547 = 8i;
                                      }
                                      if (layer_1 >= v1547) {
                                        thing = things[u32((here + cell))];  // City.java:559
                                        if (v1438) {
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
                                                  s_2 = t + (((f32(j) + 0.5f) * 0.25f) * v1705);  // City.java:562
                                                  if ((tc_isnan(s_2) || tc_isnan(best_4)) || (s_2 >= best_4)) {
                                                    best_5 = best_4;
                                                  } else {
                                                    if (v452) {
                                                      v1572 = 0i;
                                                    } else {
                                                      v1572 = 1i;
                                                    }
                                                    v1574 = v1636 + (s_2 * dx_1);  // City.java:563
                                                    v1576 = v2024 + (s_2 * ey);  // City.java:563
                                                    v1580 = (v449 + (s_2 * dz_1)) - ground[u32((here + cell))];  // City.java:563
                                                    v1581 = v1572 == 0i;  // City.java:435
                                                    if (v1581) {
                                                      from_ = 0i;
                                                    } else {
                                                      from_ = 9000000i;
                                                    }
                                                    thing_1 = things[u32(((from_ + (max(0i, min(2999i, tc_f2i(v1576))) * 3000i)) + max(0i, min(2999i, tc_f2i(v1574)))))];  // City.java:436
                                                    gx_2 = tc_fmax(0.0f, tc_fmin(2998.99f, v1574 - 0.5f));  // City.java:186
                                                    gy_2 = tc_fmax(0.0f, tc_fmin(2998.99f, v1576 - 0.5f));  // City.java:187
                                                    ix_3 = tc_f2i(gx_2);  // City.java:188
                                                    iy_3 = tc_f2i(gy_2);  // City.java:189
                                                    fx_2 = gx_2 - f32(ix_3);  // City.java:190
                                                    fy_2 = gy_2 - f32(iy_3);  // City.java:191
                                                    at_5 = (from_ + (iy_3 * 3000i)) + ix_3;  // City.java:192
                                                    v1867 = 1.0f - fx_2;  // City.java:193
                                                    a_5 = (f32(things[u32(at_5)] & 1023i) * v1867) + (f32(things[u32((at_5 + 1i))] & 1023i) * fx_2);  // City.java:193
                                                    b_4 = (f32(things[u32((at_5 + 3000i))] & 1023i) * v1867) + (f32(things[u32(((at_5 + 3000i) + 1i))] & 1023i) * fx_2);  // City.java:194
                                                    v1891 = 0.25f * ((a_5 * (1.0f - fy_2)) + (b_4 * fy_2));  // City.java:195
                                                    if (v1581) {
                                                      max_4 = tc_fmax(0.0f, tc_fmin(1.0f, (reach - (f32((thing_1 >> 10u) & 255i) * 10.5f)) / 90.0f));  // City.java:43
                                                      v1908 = (max_4 * max_4) * (3.0f - (2.0f * max_4));
                                                    } else {
                                                      v1908 = 1.0f;
                                                    }
                                                    high_1 = v1891 * v1908;  // City.java:437
                                                    if (v1581) {
                                                      gx_3 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * v1574) - 0.5f));  // City.java:200
                                                      gy_3 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * v1576) - 0.5f));  // City.java:201
                                                      ix_4 = tc_f2i(gx_3);  // City.java:202
                                                      iy_4 = tc_f2i(gy_3);  // City.java:203
                                                      fx_3 = gx_3 - f32(ix_4);  // City.java:204
                                                      fy_3 = gy_3 - f32(iy_4);  // City.java:205
                                                      at_6 = (108000000i + (iy_4 * 6000i)) + ix_4;  // City.java:206
                                                      v1929 = 1.0f - fx_3;  // City.java:207
                                                      a_6 = (f32((photo[u32(at_6)] >> 16u) & 255i) * v1929) + (f32((photo[u32((at_6 + 1i))] >> 16u) & 255i) * fx_3);  // City.java:207
                                                      b_5 = (f32((photo[u32((at_6 + 6000i))] >> 16u) & 255i) * v1929) + (f32((photo[u32(((at_6 + 6000i) + 1i))] >> 16u) & 255i) * fx_3);  // City.java:208
                                                      d = (((a_6 * (1.0f - fy_3)) + (b_5 * fy_3)) - 128.0f) * 0.0625f;
                                                    } else {
                                                      d = -8.0f;
                                                    }
                                                    switch (0i) {
                                                    default: {
                                                      round_1 = high_1 * (0.55f + (0.45f * tc_fmax(0.0f, tc_fmin(1.0f, (-d) * 0.7f))));  // City.java:439
                                                      if (!((tc_isnan(d) || tc_isnan(0.0f)) || (d >= 0.0f))) {
                                                        if (!(((thing_1 >> 26u) & 1i) != 0i)) {
                                                          if (!((tc_isnan(v1580) || tc_isnan(round_1)) || (v1580 >= round_1))) {
                                                            if (!((tc_isnan(v1580) || tc_isnan((0.28f * high_1))) || (v1580 <= (0.28f * high_1)))) {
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
                                                        h_7 = (((tc_f2i(v1574 * 1.3f) * 31i) + tc_f2i((v1580 * 1.3f) + 40.0f)) * 374761393i) + (tc_f2i(v1576 * 1.3f) * 668265263i);  // City.java:56
                                                        h_8 = (h_7 ^ bitcast<i32>(bitcast<u32>(h_7) >> 13u)) * 1274126177i;  // City.java:57
                                                        if (!((tc_isnan((f32((h_8 ^ bitcast<i32>(bitcast<u32>(h_8) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.25f)) || ((f32((h_8 ^ bitcast<i32>(bitcast<u32>(h_8) >> 16u)) & 65535i) * 1.5258789e-5f) <= 0.25f))) {
                                                          h_9 = (((tc_f2i(v1574 * 5.5f) * 31i) + tc_f2i((v1580 * 5.5f) + 40.0f)) * 374761393i) + (tc_f2i(v1576 * 5.5f) * 668265263i);  // City.java:56
                                                          h_10 = (h_9 ^ bitcast<i32>(bitcast<u32>(h_9) >> 13u)) * 1274126177i;  // City.java:57
                                                          if (!((tc_isnan((f32((h_10 ^ bitcast<i32>(bitcast<u32>(h_10) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_10 ^ bitcast<i32>(bitcast<u32>(h_10) >> 16u)) & 65535i) * 1.5258789e-5f) <= 0.45f))) {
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
                                                      glow[u32((3i * id))] = (-2.0f);  // City.java:565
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
                                          out = v1705;
                                          state_1 = state;
                                          found_5 = found;
                                          break;
                                        } else {
                                          out = v1705;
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
                                                  v1726 = 0i;
                                                  jump = 1i; break;
                                                }
                                              }
                                              }
                                              if (jump == 1i) {
                                                jump = 0i;
                                                break;
                                              }
                                              v1726 = 1i;
                                            }
                                            }
                                            if (v1726 == 0i) {
                                              best_3 = best_2;
                                              break;
                                            }
                                          }
                                          what = shapes[u32(((4i + (layer_1 * 9000000i)) + cell))];  // City.java:331
                                          if (what == 0i) {
                                            found_4 = 1.0e9f;
                                          } else {
                                            v1728 = what <= 0i;  // City.java:333
                                            if (v1728) {
                                              what_1 = shapes[u32(((4i + (layer_1 * 9000000i)) + cell))];  // City.java:237
                                              if (what_1 >= 0i) {
                                                is_2 = what_1;
                                              } else {
                                                at_3 = (shapes[0u] - what_1) - 1i;  // City.java:240
                                                is = shapes[u32(at_3)];  // City.java:241
                                                many_1 = shapes[u32((at_3 + 1i))];  // City.java:242
                                                v2044 = cell % 3000i;  // City.java:243
                                                mx = f32(v2044) + 0.513f;  // City.java:243
                                                v2047 = cell / 3000i;  // City.java:244
                                                my = f32(v2047) + 0.507f;  // City.java:244
                                                dx_2 = x_1 - mx;  // City.java:245
                                                dy_2 = y_1 - my;  // City.java:246
                                                v2050 = at_3 + 2i;  // City.java:249
                                                i_3 = 0i;
                                                last = 0.0f;
                                                loop {
                                                  if (i_3 >= many_1) {
                                                    is_2 = is;
                                                    break;
                                                  } else {
                                                    wall = shapes[u32((v2050 + i_3))];  // City.java:249
                                                    w = shapes[2u] + (wall * 7i);  // City.java:250
                                                    ax_1 = forms[u32(w)];  // City.java:251
                                                    ay_1 = forms[u32((w + 1i))];  // City.java:252
                                                    bx_2 = forms[u32((w + 2i))] - ax_1;  // City.java:253
                                                    by_2 = forms[u32((w + 3i))] - ay_1;  // City.java:254
                                                    turn_1 = (bx_2 * dy_2) - (by_2 * dx_2);  // City.java:255
                                                    if (turn_1 == 0.0f) {
                                                      last_1 = last;
                                                      is_1 = is;
                                                    } else {
                                                      v2068 = mx - ax_1;  // City.java:257
                                                      v2070 = my - ay_1;  // City.java:257
                                                      s = ((by_2 * v2068) - (bx_2 * v2070)) / turn_1;  // City.java:257
                                                      along = ((dy_2 * v2068) - (dx_2 * v2070)) / turn_1;  // City.java:258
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
                                                              v2082 = shapes[1u] + (2i * wall);  // City.java:261
                                                              if ((tc_isnan(turn_1) || tc_isnan(0.0f)) || (turn_1 <= 0.0f)) {
                                                                v2084 = 1i;
                                                              } else {
                                                                v2084 = 0i;
                                                              }
                                                              is_1 = shapes[u32((v2082 + v2084))];  // City.java:261
                                                              last_1 = s;
                                                            }
                                                          }
                                                        }
                                                      }
                                                    }
                                                    i_3 = i_3 + 1i;  // City.java:248
                                                    last = last_1;
                                                    is = is_1;
                                                  }
                                                }
                                              }
                                              now = is_2;
                                            } else {
                                              now = what;
                                            }
                                            if (v1728) {
                                              at_4 = (shapes[0u] - what) - 1i;
                                            } else {
                                              at_4 = 0i;
                                            }
                                            if (v1728) {
                                              many_2 = shapes[u32((at_4 + 1i))];
                                            } else {
                                              many_2 = 0i;
                                            }
                                            v1736 = at_4 + 2i;  // City.java:345
                                            v1737 = layer_1 != 0i;  // City.java:97
                                            v1738 = layer_1 != 1i;  // City.java:101
                                            v1739 = layer_1 != 2i;  // City.java:103
                                            v1740 = layer_1 != 8i;  // City.java:105
                                            v1741 = layer_1 <= 2i;  // City.java:107
                                            step_ = 0i;
                                            go = 1i;
                                            a_1 = t;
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
                                                  i_4 = 0i;
                                                  next = v1546;
                                                  through = -1i;
                                                  left_1 = 0i;
                                                  loop {
                                                    if (i_4 >= many_2) {
                                                      break;
                                                    } else {
                                                      switch (0i) {
                                                      default: {
                                                        one_1 = shapes[u32((v1736 + i_4))];  // City.java:345
                                                        w_1 = shapes[2u] + (one_1 * 7i);  // City.java:346
                                                        ax_2 = v1636 - forms[u32(w_1)];  // City.java:347
                                                        ay_2 = v2024 - forms[u32((w_1 + 1i))];  // City.java:348
                                                        bx_3 = forms[u32((w_1 + 2i))] - forms[u32(w_1)];  // City.java:349
                                                        by_3 = forms[u32((w_1 + 3i))] - forms[u32((w_1 + 1i))];  // City.java:350
                                                        turn_2 = (bx_3 * ey) - (by_3 * dx_1);  // City.java:351
                                                        if (turn_2 == 0.0f) {
                                                          next_1 = next;
                                                          through_1 = through;
                                                          left_3 = left_1;
                                                        } else {
                                                          s_1 = ((by_3 * ax_2) - (bx_3 * ay_2)) / turn_2;  // City.java:353
                                                          if (!(s_1 > a_1)) {
                                                            if ((tc_isnan(s_1) || tc_isnan(a_1)) || (s_1 != a_1)) {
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
                                                              along_1 = (ay_2 + (s_1 * ey)) / by_3;
                                                            } else {
                                                              along_1 = (ax_2 + (s_1 * dx_1)) / bx_3;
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
                                                      i_4 = i_4 + 1i;  // City.java:344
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
                                                      max_ = tc_fmax(0.0f, tc_fmin(1.0f, (view[u32((t0 + 6i))] - (forms[u32((r + 13i))] * 10.5f)) / 90.0f));  // City.java:43
                                                      v1806 = (max_ * max_) * (3.0f - (2.0f * max_));  // City.java:52
                                                      year = view[u32((t0 + 5i))];  // City.java:93
                                                      step_1 = forms[u32((r + 14i))];  // City.java:94
                                                      came = forms[u32((r + 15i))];  // City.java:95
                                                      if (!v1737) {
                                                        if (!((tc_isnan(step_1) || tc_isnan(0.0f)) || (step_1 <= 0.0f))) {
                                                          v2090 = step_1 - tc_fmin(4.0f, step_1);  // City.java:98
                                                          max_1 = tc_fmax(0.0f, tc_fmin(1.0f, (year - v2090) / (step_1 - v2090)));  // City.java:43
                                                          is_3 = (max_1 * max_1) * (3.0f - (2.0f * max_1));
                                                          break;
                                                        }
                                                      }
                                                      if (!v1737) {
                                                        if (!((tc_isnan(came) || tc_isnan(0.0f)) || (came <= 0.0f))) {
                                                          v2101 = came - 1.0f;  // City.java:100
                                                          max_2 = tc_fmax(0.0f, tc_fmin(1.0f, (year - v2101) / (came - v2101)));  // City.java:43
                                                          is_3 = v1806 * ((max_2 * max_2) * (3.0f - (2.0f * max_2)));  // City.java:100
                                                          break;
                                                        }
                                                      }
                                                      if (v1738) {
                                                        if (v1739) {
                                                          if (v1740) {
                                                            if (v1741) {
                                                              is_3 = v1806;
                                                            } else {
                                                              is_3 = view[u32(((t0 + layer_1) - 3i))] * (1.0f - v1806);  // City.java:108
                                                            }
                                                          } else {
                                                            is_3 = view[u32((t0 + 8i))];  // City.java:106
                                                          }
                                                        } else {
                                                          is_3 = view[u32((t0 + 7i))];  // City.java:104
                                                        }
                                                      } else {
                                                        v2111 = came - 1.0f;  // City.java:102
                                                        max_3 = tc_fmax(0.0f, tc_fmin(1.0f, (year - v2111) / (came - v2111)));  // City.java:43
                                                        is_3 = v1806 * (1.0f - ((max_3 * max_3) * (3.0f - (2.0f * max_3))));  // City.java:102
                                                      }
                                                    }
                                                    }
                                                    if ((tc_isnan(is_3) || tc_isnan(0.002f)) || (is_3 <= 0.002f)) {
                                                      go_2 = go;
                                                      found_3 = found_1;
                                                    } else {
                                                      x_2 = v1636 - forms[u32((r + 3i))];  // City.java:308
                                                      y_2 = v2024 - forms[u32((r + 4i))];  // City.java:309
                                                      z_2 = v449 - forms[u32((r + 12i))];  // City.java:310
                                                      steep = forms[u32((r + 5i))];  // City.java:290
                                                      if ((tc_isnan(steep) || tc_isnan(0.0f)) || (steep != 0.0f)) {
                                                        if ((tc_isnan(steep) || tc_isnan(0.0f)) || (steep <= 0.0f)) {
                                                          v2150 = 3i;
                                                        } else {
                                                          v2150 = 4i;
                                                        }
                                                      } else {
                                                        v2150 = 1i;
                                                      }
                                                      k_3 = 0i;
                                                      b_1 = next;
                                                      a_2 = a_1;
                                                      loop {
                                                        if (k_3 >= v2150) {
                                                          break;
                                                        } else {
                                                          steep_1 = forms[u32((r + 5i))];  // City.java:271
                                                          forms_val = forms[u32(r)];  // City.java:272
                                                          if ((tc_isnan(steep_1) || tc_isnan(0.0f)) || (steep_1 != 0.0f)) {
                                                            cos_ = forms[u32((r + 6i))];  // City.java:276
                                                            sin_ = forms[u32((r + 7i))];  // City.java:277
                                                            u = (x_2 * cos_) + (y_2 * sin_);  // City.java:278
                                                            v = (y_2 * cos_) - (x_2 * sin_);  // City.java:279
                                                            if ((tc_isnan(steep_1) || tc_isnan(0.0f)) || (steep_1 <= 0.0f)) {
                                                              if (k_3 != 2i) {
                                                                v2179 = -steep_1;  // City.java:283
                                                                forms_val_1 = forms[u32((r + 1i))];  // City.java:283
                                                                if (k_3 != 0i) {
                                                                  v2183 = -v;
                                                                } else {
                                                                  v2183 = v;
                                                                }
                                                                v2186 = v2179 * (forms_val_1 + v2183);
                                                              } else {
                                                                v2186 = forms[u32((r + 2i))];
                                                              }
                                                              h_4 = forms_val + v2186;  // City.java:283
                                                            } else {
                                                              if (k_3 != 0i) {
                                                                if (k_3 != 1i) {
                                                                  if (k_3 != 2i) {
                                                                    v2175 = -v;
                                                                  } else {
                                                                    v2175 = v;
                                                                  }
                                                                } else {
                                                                  v2175 = -u;
                                                                }
                                                              } else {
                                                                v2175 = u;
                                                              }
                                                              h_4 = forms_val - (steep_1 * v2175);  // City.java:281
                                                            }
                                                          } else {
                                                            h_4 = forms_val + ((forms[u32((r + 1i))] * x_2) + (forms[u32((r + 2i))] * y_2));  // City.java:274
                                                          }
                                                          above = z_2 - (is_3 * h_4);  // City.java:315
                                                          steep_2 = forms[u32((r + 5i))];  // City.java:271
                                                          h_5 = forms[u32(r)] * 0.0f;  // City.java:272
                                                          if ((tc_isnan(steep_2) || tc_isnan(0.0f)) || (steep_2 != 0.0f)) {
                                                            cos_1 = forms[u32((r + 6i))];  // City.java:276
                                                            sin_1 = forms[u32((r + 7i))];  // City.java:277
                                                            u_1 = (dx_1 * cos_1) + (ey * sin_1);  // City.java:278
                                                            v_1 = (ey * cos_1) - (dx_1 * sin_1);  // City.java:279
                                                            if ((tc_isnan(steep_2) || tc_isnan(0.0f)) || (steep_2 <= 0.0f)) {
                                                              if (k_3 != 2i) {
                                                                v2210 = -steep_2;  // City.java:283
                                                                v2212 = forms[u32((r + 1i))] * 0.0f;  // City.java:283
                                                                if (k_3 != 0i) {
                                                                  v2215 = -v_1;
                                                                } else {
                                                                  v2215 = v_1;
                                                                }
                                                                v2218 = v2210 * (v2212 + v2215);
                                                              } else {
                                                                v2218 = forms[u32((r + 2i))] * 0.0f;
                                                              }
                                                              h_6 = h_5 + v2218;  // City.java:283
                                                            } else {
                                                              if (k_3 != 0i) {
                                                                if (k_3 != 1i) {
                                                                  if (k_3 != 2i) {
                                                                    v2205 = -v_1;
                                                                  } else {
                                                                    v2205 = v_1;
                                                                  }
                                                                } else {
                                                                  v2205 = -u_1;
                                                                }
                                                              } else {
                                                                v2205 = u_1;
                                                              }
                                                              h_6 = h_5 - (steep_2 * v2205);  // City.java:281
                                                            }
                                                          } else {
                                                            h_6 = h_5 + ((forms[u32((r + 1i))] * dx_1) + (forms[u32((r + 2i))] * ey));  // City.java:274
                                                          }
                                                          rise = dz_1 - (is_3 * h_6);  // City.java:316
                                                          if ((tc_isnan(abs(rise)) || tc_isnan(1.0e-7f)) || (abs(rise) >= 1.0e-7f)) {
                                                            if ((tc_isnan(rise) || tc_isnan(0.0f)) || (rise >= 0.0f)) {
                                                              b_3 = tc_fmin(b_1, (-above) / rise);  // City.java:322
                                                              a_3 = a_2;
                                                            } else {
                                                              a_3 = tc_fmax(a_2, (-above) / rise);  // City.java:320
                                                              b_3 = b_1;
                                                            }
                                                          } else {
                                                            if ((tc_isnan(above) || tc_isnan(0.0f)) || (above <= 0.0f)) {
                                                              b_2 = b_1;
                                                            } else {
                                                              b_2 = -1.0f;
                                                            }
                                                            b_3 = b_2;
                                                            a_3 = a_2;
                                                          }
                                                          k_3 = k_3 + 1i;  // City.java:314
                                                          b_1 = b_3;
                                                          a_2 = a_3;
                                                        }
                                                      }
                                                      if ((tc_isnan(a_2) || tc_isnan(b_1)) || (a_2 > b_1)) {
                                                        v2137 = 1.0e9f;
                                                      } else {
                                                        v2137 = a_2;
                                                      }
                                                      if ((tc_isnan(v2137) || tc_isnan(best_2)) || (v2137 >= best_2)) {
                                                        found_2 = found_1;
                                                      } else {
                                                        glow[u32((3i * id))] = f32((now_1 * 9i) + layer_1);  // City.java:370
                                                        if ((tc_isnan(v2137) || tc_isnan(a_1)) || (v2137 > a_1)) {
                                                          v1829 = -1.0f;
                                                        } else {
                                                          v1829 = f32(wall_1);
                                                        }
                                                        glow[u32(((3i * id) + 1i))] = v1829;  // City.java:371
                                                        glow[u32(((3i * id) + 2i))] = f32(before);  // City.java:372
                                                        found_2 = v2137;
                                                      }
                                                      if ((tc_isnan(v2137) || tc_isnan(1.0e9f)) || (v2137 != 1.0e9f)) {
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
                                                    v1835 = left_1 == 0i;  // City.java:381
                                                    if (v1835) {
                                                      v1836 = 1i;
                                                    } else {
                                                      v1836 = 0i;
                                                    }
                                                    now_2 = shapes[u32((pair + v1836))];  // City.java:381
                                                    if (v1835) {
                                                      v1839 = 0i;
                                                    } else {
                                                      v1839 = 1i;
                                                    }
                                                    switch (0i) {
                                                    default: {
                                                      before_1 = shapes[u32((pair + v1839))];  // City.java:382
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
                                                    a_4 = next;
                                                    wall_2 = through;
                                                    now_3 = now_2;
                                                    before_2 = before_1;
                                                  } else {
                                                    go_4 = 0i;
                                                    a_4 = a_1;
                                                    wall_2 = wall_1;
                                                    now_3 = now_1;
                                                    before_2 = before;
                                                  }
                                                  step_ = step_ + 1i;  // City.java:340
                                                  go = go_4;
                                                  a_1 = a_4;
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
                              t_1 = t + out;  // City.java:576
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
                i_2 = i_2 + 1i;  // City.java:530
                state = state_2;
                t = t_1;
                found = found_6;
              }
            }
          }
          if (state != 1i) {
            v1587 = -t;
          } else {
            v1587 = tc_fmax(found, 0.001f);
          }
          smoke = 1.0f - day;  // City.java:1559
          v1591 = 0.44f + ((-0.03999999f) * smoke);  // City.java:47
          v1594 = 0.5f + ((-0.099999994f) * smoke);  // City.java:47
          v1598 = 0.64f + ((-0.22f) * smoke);  // City.java:47
          if ((tc_isnan(v1587) || tc_isnan(0.0f)) || (v1587 > 0.0f)) {
            switch (0i) {
            default: {
              met = tc_f2i(glow[u32((3i * id))]);  // City.java:1570
              wall_3 = tc_f2i(glow[u32(((3i * id) + 1i))]);  // City.java:1571
              x_3 = x + (v444 + (v1587 * dx_1));  // City.java:1572
              y_3 = y + (v446 + (v1587 * dy_1));  // City.java:1573
              z_3 = z + (v448 + (v1587 * dz_1));  // City.java:1574
              if (met != (-2i)) {
                v485 = met < 0i;  // City.java:1585
                if (!v485) {
                  if (!(wall_3 >= 0i)) {
                    hx_1 = 0.0f;
                    hy_1 = 0.0f;
                    hz = 1.0f;
                    cr_1 = 0.13f;
                    cg_1 = 0.13f;
                    cb_1 = 0.13f;
                    break;
                  }
                }
                if (v485) {
                  hx_1 = 0.0f;
                  hy_1 = 0.0f;
                  hz = 1.0f;
                  cr_1 = 0.2f;
                  cg_1 = 0.19f;
                  cb_1 = 0.17f;
                } else {
                  switch (0i) {
                  default: {
                    layer_2 = met % 9i;  // City.java:1590
                    v487 = met / 9i;  // City.java:1591
                    r0 = v487 * 17i;  // City.java:1591
                    plot = f32(tc_f2i(forms[u32((r0 + 10i))]) & 63i) * 0.015625f;  // City.java:1592
                    if (!(layer_2 <= 2i)) {
                      if (!(layer_2 >= 8i)) {
                        v497 = layer_2 - 3i;  // City.java:1593
                        forms_val_2 = forms[u32((r0 + 8i))];  // City.java:1593
                        if ((tc_isnan(plot) || tc_isnan(0.5f)) || (plot <= 0.5f)) {
                          two = 0i;
                        } else {
                          two = 1i;
                        }
                        switch (0i) {
                        default: {
                          v651 = plot * 7.7f;  // City.java:720
                          six = tc_f2i((v651 - floor(v651)) * 5.99f);  // City.java:720
                          is_7 = 6i + two;  // City.java:721
                          if (v497 != 0i) {
                            if ((tc_isnan(forms_val_2) || tc_isnan(6.3f)) || (forms_val_2 >= 6.3f)) {
                              v661 = (tc_isnan(forms_val_2) || tc_isnan(11.5f)) || (forms_val_2 <= 11.5f);  // City.java:726
                              if (!v661) {
                                if (!(v497 >= 3i)) {
                                  is_10 = 12i + two;  // City.java:727
                                  break;
                                }
                              }
                              if (!v661) {
                                if (!(v497 != 3i)) {
                                  if (six >= 2i) {
                                    if (six >= 4i) {
                                      is_8 = 12i + six;
                                    } else {
                                      is_8 = six - 2i;
                                    }
                                  } else {
                                    is_8 = 12i + six;
                                  }
                                  is_10 = is_8;
                                  break;
                                }
                              }
                              if (v661) {
                                is_10 = is_7;
                              } else {
                                if (six >= 2i) {
                                  is_9 = 14i + six;
                                } else {
                                  is_9 = six;
                                }
                                is_10 = is_9;
                              }
                            } else {
                              is_10 = 2i + two;  // City.java:725
                            }
                          } else {
                            is_10 = 20i + two;  // City.java:723
                          }
                        }
                        }
                        skin = is_10;
                        break;
                      }
                    }
                    skin = max(0i, tc_f2i(forms[u32((r0 + 9i))]) - 1i);
                  }
                  }
                  cr = 0.62f * (f32(walls[u32(((skin * 16i) + 8i))]) * 1.5258789e-5f);  // City.java:1594
                  cg = 0.62f * (f32(walls[u32((((skin * 16i) + 8i) + 1i))]) * 1.5258789e-5f);  // City.java:1595
                  cb = 0.62f * (f32(walls[u32((((skin * 16i) + 8i) + 2i))]) * 1.5258789e-5f);  // City.java:1596
                  w_2 = shapes[2u] + (wall_3 * 7i);  // City.java:1597
                  bx_4 = forms[u32((w_2 + 2i))] - forms[u32(w_2)];  // City.java:1598
                  by_4 = forms[u32((w_2 + 3i))] - forms[u32((w_2 + 1i))];  // City.java:1599
                  one_2 = inverseSqrt(tc_fmax(1.0e-6f, (bx_4 * bx_4) + (by_4 * by_4)));  // City.java:1600
                  hx = (-by_4) * one_2;  // City.java:1601
                  hy = (-bx_4) * one_2;  // City.java:1602
                  if ((tc_isnan(((hx * dx_1) + (hy * dy_1))) || tc_isnan(0.0f)) || (((hx * dx_1) + (hy * dy_1)) <= 0.0f)) {
                    hx_1 = hx;
                    hy_1 = hy;
                    hz = 0.0f;
                    cr_1 = cr;
                    cg_1 = cg;
                    cb_1 = cb;
                  } else {
                    hx_1 = -hx;  // City.java:1605
                    hy_1 = -hy;  // City.java:1606
                    hz = 0.0f;
                    cr_1 = cr;
                    cg_1 = cg;
                    cb_1 = cb;
                  }
                }
              } else {
                hx_1 = 0.0f;
                hy_1 = 0.0f;
                hz = 1.0f;
                cr_1 = 0.1f;
                cg_1 = 0.13f;
                cb_1 = 0.05f;
              }
            }
            }
            sun = tc_fmax(0.0f, ((hx_1 * view[22u]) + (hy_1 * view[23u])) + (hz * view[24u])) * (1.0f - night);  // City.java:1609
            if ((tc_isnan(sun) || tc_isnan(0.01f)) || (sun <= 0.01f)) {
              sun_1 = sun;
            } else {
              v568 = x_3 + (hx_1 * 0.12f);  // City.java:1610
              v570 = y_3 + (hy_1 * 0.12f);  // City.java:1610
              v574 = (z_3 + (hz * 0.12f)) + 0.02f;  // City.java:1610
              view_val = view[22u];  // City.java:1610
              view_val_1 = view[23u];  // City.java:1610
              view_val_2 = view[24u];  // City.java:1610
              if (v452) {
                if (t0 != 40i) {
                  world_1 = 1i;
                } else {
                  world_1 = 0i;
                }
              } else {
                world_1 = 2i;
              }
              cells_1 = world_1 * 9000000i;  // City.java:515
              smalls_1 = 27000000i + ((world_1 * 375i) * 375i);  // City.java:516
              bigs_1 = 27421875i + ((world_1 * 47i) * 47i);  // City.java:517
              if (v452) {
                here_1 = 0i;
              } else {
                here_1 = 9000000i;
              }
              if (v452) {
                reach_1 = view[u32((t0 + 6i))];
              } else {
                reach_1 = view[u32((t0 + 8i))];
              }
              if (v452) {
                most_1 = view[101u];
              } else {
                most_1 = 330.0f;
              }
              if (v1415) {
                if (k_2 != 0i) {
                  if (k_2 != 1i) {
                    v1235 = 690.0f;
                  } else {
                    v1235 = 2900.0f;
                  }
                } else {
                  v1235 = -3147.0f;
                }
                v843 = (((v568 - v1235) + 320.0f) + 100.0f) + f32(k_2 * 700i);
              } else {
                v843 = v568 + 1500.0f;
              }
              if (v1415) {
                if (k_2 != 0i) {
                  if (k_2 != 1i) {
                    v1349 = -1650.0f;
                  } else {
                    v1349 = 320.0f;
                  }
                } else {
                  v1349 = -1915.0f;
                }
                v1230 = ((v1349 + 320.0f) + 100.0f) - v570;
              } else {
                v1230 = 1500.0f - v570;
              }
              if (v1415) {
                left_4 = 103.0f + f32(k_2 * 700i);
              } else {
                left_4 = 1.0f;
              }
              if (v1415) {
                up_2 = 103.0f;
              } else {
                up_2 = 1.0f;
              }
              if (v1415) {
                wide_2 = 634.0f;
              } else {
                wide_2 = 2998.0f;
              }
              ey_1 = -view_val_1;  // City.java:526
              v691 = left_4 + wide_2;  // City.java:534
              v692 = up_2 + wide_2;  // City.java:534
              v693 = view_val_2 >= 0.0f;  // City.java:534
              v694 = (tc_isnan(view_val) || tc_isnan(1.0e-6f)) || (view_val <= 1.0e-6f);  // City.java:494
              v695 = (tc_isnan(view_val) || tc_isnan((-1.0e-6f))) || (view_val >= (-1.0e-6f));  // City.java:494
              v696 = (tc_isnan(ey_1) || tc_isnan(1.0e-6f)) || (ey_1 <= 1.0e-6f);  // City.java:495
              v697 = (tc_isnan(ey_1) || tc_isnan((-1.0e-6f))) || (ey_1 >= (-1.0e-6f));  // City.java:495
              v698 = (tc_isnan(reach_1) || tc_isnan(0.0f)) || (reach_1 <= 0.0f);  // City.java:560
              i_5 = 0i;
              state_3 = 0i;
              t_2 = 0.05f;
              found_7 = 0.0f;
              loop {
                if (i_5 >= 3000i) {
                  break;
                } else {
                  if (state_3 != 0i) {
                    break;
                  } else {
                    switch (0i) {
                    default: {
                      switch (0i) {
                      default: {
                        x_4 = v843 + (t_2 * view_val);  // City.java:531
                        y_4 = v1230 + (t_2 * ey_1);  // City.java:532
                        z_4 = v574 + (t_2 * view_val_2);  // City.java:533
                        if (!(x_4 < left_4)) {
                          if (!(y_4 < up_2)) {
                            if (!(x_4 > v691)) {
                              if (!(y_4 > v692)) {
                                if (!((tc_isnan(z_4) || tc_isnan(most_1)) || (z_4 <= most_1))) {
                                  if (v693) {
                                    break;
                                  }
                                }
                                if ((tc_isnan(t_2) || tc_isnan(200.0f)) || (t_2 <= 200.0f)) {
                                  bx_5 = floor(x_4 * 0.015625f) * 64.0f;  // City.java:492
                                  by_5 = floor(y_4 * 0.015625f) * 64.0f;  // City.java:493
                                  if (v694) {
                                    if (v695) {
                                      tx_3 = 1.0e9f;
                                    } else {
                                      tx_3 = (bx_5 - x_4) / view_val;
                                    }
                                  } else {
                                    tx_3 = ((bx_5 + 64.0f) - x_4) / view_val;
                                  }
                                  if (v696) {
                                    if (v697) {
                                      ty_3 = 1.0e9f;
                                    } else {
                                      ty_3 = (by_5 - y_4) / ey_1;
                                    }
                                  } else {
                                    ty_3 = ((by_5 + 64.0f) - y_4) / ey_1;
                                  }
                                  v858 = tc_fmax(0.0f, tc_fmin(tx_3, ty_3)) + 0.02f;  // City.java:496
                                  low_3 = tc_fmin(z_4, z_4 + (v858 * view_val_2));  // City.java:538
                                  v861 = tc_f2i(y_4);  // City.java:539
                                  v863 = v861 / 64i;  // City.java:539
                                  v866 = tc_f2i(x_4);  // City.java:539
                                  v867 = v866 / 64i;  // City.java:539
                                  if ((tc_isnan(low_3) || tc_isnan(high[u32(((bigs_1 + (v863 * 47i)) + v867))])) || (low_3 > high[u32(((bigs_1 + (v863 * 47i)) + v867))])) {
                                    out_1 = v858;
                                    state_4 = state_3;
                                    found_12 = found_7;
                                  } else {
                                    bx_6 = floor(x_4 * 0.125f) * 8.0f;  // City.java:492
                                    by_6 = floor(y_4 * 0.125f) * 8.0f;  // City.java:493
                                    if (v694) {
                                      if (v695) {
                                        tx_4 = 1.0e9f;
                                      } else {
                                        tx_4 = (bx_6 - x_4) / view_val;
                                      }
                                    } else {
                                      tx_4 = ((bx_6 + 8.0f) - x_4) / view_val;
                                    }
                                    if (v696) {
                                      if (v697) {
                                        ty_4 = 1.0e9f;
                                      } else {
                                        ty_4 = (by_6 - y_4) / ey_1;
                                      }
                                    } else {
                                      ty_4 = ((by_6 + 8.0f) - y_4) / ey_1;
                                    }
                                    v886 = tc_fmax(0.0f, tc_fmin(tx_4, ty_4)) + 0.02f;  // City.java:496
                                    low_4 = tc_fmin(z_4, z_4 + (v886 * view_val_2));  // City.java:541
                                    v889 = v861 / 8i;  // City.java:542
                                    v892 = v866 / 8i;  // City.java:542
                                    if ((tc_isnan(low_4) || tc_isnan(high[u32(((smalls_1 + (v889 * 375i)) + v892))])) || (low_4 > high[u32(((smalls_1 + (v889 * 375i)) + v892))])) {
                                      out_1 = v886;
                                      state_4 = state_3;
                                      found_12 = found_7;
                                    } else {
                                      floor_2 = floor(x_4);  // City.java:492
                                      floor_3 = floor(y_4);  // City.java:493
                                      if (v694) {
                                        if (v695) {
                                          tx_5 = 1.0e9f;
                                        } else {
                                          tx_5 = (floor_2 - x_4) / view_val;
                                        }
                                      } else {
                                        tx_5 = ((floor_2 + 1.0f) - x_4) / view_val;
                                      }
                                      if (v696) {
                                        if (v697) {
                                          ty_5 = 1.0e9f;
                                        } else {
                                          ty_5 = (floor_3 - y_4) / ey_1;
                                        }
                                      } else {
                                        ty_5 = ((floor_3 + 1.0f) - y_4) / ey_1;
                                      }
                                      v911 = tc_fmax(0.0f, tc_fmin(tx_5, ty_5)) + 0.02f;  // City.java:496
                                      v913 = z_4 + (v911 * view_val_2);  // City.java:544
                                      low_5 = tc_fmin(z_4, v913);  // City.java:544
                                      cell_1 = (v861 * 3000i) + v866;  // City.java:545
                                      if ((tc_isnan(low_5) || tc_isnan((high[u32((cells_1 + cell_1))] + 0.3f))) || (low_5 > (high[u32((cells_1 + cell_1))] + 0.3f))) {
                                        out_1 = v911;
                                        state_4 = state_3;
                                        found_12 = found_7;
                                      } else {
                                        switch (0i) {
                                        default: {
                                          gx_4 = tc_fmax(0.0f, tc_fmin(2998.99f, x_4 - 0.5f));  // City.java:174
                                          gy_4 = tc_fmax(0.0f, tc_fmin(2998.99f, y_4 - 0.5f));  // City.java:175
                                          ix_5 = tc_f2i(gx_4);  // City.java:176
                                          iy_5 = tc_f2i(gy_4);  // City.java:177
                                          fx_4 = gx_4 - f32(ix_5);  // City.java:178
                                          fy_4 = gy_4 - f32(iy_5);  // City.java:179
                                          at_7 = (here_1 + (iy_5 * 3000i)) + ix_5;  // City.java:180
                                          v735 = 1.0f - fx_4;  // City.java:181
                                          a_7 = z_4 - ((((ground[u32(at_7)] * v735) + (ground[u32((at_7 + 1i))] * fx_4)) * (1.0f - fy_4)) + (((ground[u32((at_7 + 3000i))] * v735) + (ground[u32(((at_7 + 3000i) + 1i))] * fx_4)) * fy_4));  // City.java:548
                                          gx_5 = tc_fmax(0.0f, tc_fmin(2998.99f, (x_4 + (v911 * view_val)) - 0.5f));  // City.java:174
                                          gy_5 = tc_fmax(0.0f, tc_fmin(2998.99f, (y_4 + (v911 * ey_1)) - 0.5f));  // City.java:175
                                          ix_6 = tc_f2i(gx_5);  // City.java:176
                                          iy_6 = tc_f2i(gy_5);  // City.java:177
                                          fx_5 = gx_5 - f32(ix_6);  // City.java:178
                                          fy_5 = gy_5 - f32(iy_6);  // City.java:179
                                          at_8 = (here_1 + (iy_6 * 3000i)) + ix_6;  // City.java:180
                                          v769 = 1.0f - fx_5;  // City.java:181
                                          b_6 = v913 - ((((ground[u32(at_8)] * v769) + (ground[u32((at_8 + 1i))] * fx_5)) * (1.0f - fy_5)) + (((ground[u32((at_8 + 3000i))] * v769) + (ground[u32(((at_8 + 3000i) + 1i))] * fx_5)) * fy_5));  // City.java:549
                                          if (!(a_7 <= 0.0f)) {
                                            if ((tc_isnan(b_6) || tc_isnan(0.0f)) || (b_6 > 0.0f)) {
                                              best_8 = 1.0e9f;
                                              break;
                                            }
                                          }
                                          if ((tc_isnan(a_7) || tc_isnan(0.0f)) || (a_7 > 0.0f)) {
                                            best_7 = t_2 + ((v911 * a_7) / (a_7 - b_6));
                                          } else {
                                            best_7 = t_2;
                                          }
                                          glow[u32((3i * id))] = (-1.0f);  // City.java:552
                                          best_8 = best_7;
                                        }
                                        }
                                        if (v1415) {
                                          layer_3 = 8i;
                                        } else {
                                          layer_3 = 0i;
                                        }
                                        v797 = t_2 + v911;  // City.java:556
                                        layer_4 = layer_3;
                                        best_9 = best_8;
                                        loop {
                                          if (v1415) {
                                            v798 = 9i;
                                          } else {
                                            v798 = 8i;
                                          }
                                          if (layer_4 >= v798) {
                                            thing_2 = things[u32((here_1 + cell_1))];  // City.java:559
                                            if (v698) {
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
                                                      s_5 = t_2 + (((f32(j_1) + 0.5f) * 0.25f) * v911);  // City.java:562
                                                      if ((tc_isnan(s_5) || tc_isnan(best_11)) || (s_5 >= best_11)) {
                                                        best_12 = best_11;
                                                      } else {
                                                        if (v452) {
                                                          v823 = 0i;
                                                        } else {
                                                          v823 = 1i;
                                                        }
                                                        v825 = v843 + (s_5 * view_val);  // City.java:563
                                                        v827 = v1230 + (s_5 * ey_1);  // City.java:563
                                                        v831 = (v574 + (s_5 * view_val_2)) - ground[u32((here_1 + cell_1))];  // City.java:563
                                                        v832 = v823 == 0i;  // City.java:435
                                                        if (v832) {
                                                          from_1 = 0i;
                                                        } else {
                                                          from_1 = 9000000i;
                                                        }
                                                        thing_3 = things[u32(((from_1 + (max(0i, min(2999i, tc_f2i(v827))) * 3000i)) + max(0i, min(2999i, tc_f2i(v825)))))];  // City.java:436
                                                        gx_6 = tc_fmax(0.0f, tc_fmin(2998.99f, v825 - 0.5f));  // City.java:186
                                                        gy_6 = tc_fmax(0.0f, tc_fmin(2998.99f, v827 - 0.5f));  // City.java:187
                                                        ix_7 = tc_f2i(gx_6);  // City.java:188
                                                        iy_7 = tc_f2i(gy_6);  // City.java:189
                                                        fx_6 = gx_6 - f32(ix_7);  // City.java:190
                                                        fy_6 = gy_6 - f32(iy_7);  // City.java:191
                                                        at_11 = (from_1 + (iy_7 * 3000i)) + ix_7;  // City.java:192
                                                        v1073 = 1.0f - fx_6;  // City.java:193
                                                        a_12 = (f32(things[u32(at_11)] & 1023i) * v1073) + (f32(things[u32((at_11 + 1i))] & 1023i) * fx_6);  // City.java:193
                                                        b_10 = (f32(things[u32((at_11 + 3000i))] & 1023i) * v1073) + (f32(things[u32(((at_11 + 3000i) + 1i))] & 1023i) * fx_6);  // City.java:194
                                                        v1097 = 0.25f * ((a_12 * (1.0f - fy_6)) + (b_10 * fy_6));  // City.java:195
                                                        if (v832) {
                                                          max_9 = tc_fmax(0.0f, tc_fmin(1.0f, (reach_1 - (f32((thing_3 >> 10u) & 255i) * 10.5f)) / 90.0f));  // City.java:43
                                                          v1114 = (max_9 * max_9) * (3.0f - (2.0f * max_9));
                                                        } else {
                                                          v1114 = 1.0f;
                                                        }
                                                        high_2 = v1097 * v1114;  // City.java:437
                                                        if (v832) {
                                                          gx_7 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * v825) - 0.5f));  // City.java:200
                                                          gy_7 = tc_fmax(0.0f, tc_fmin(5998.99f, (2.0f * v827) - 0.5f));  // City.java:201
                                                          ix_8 = tc_f2i(gx_7);  // City.java:202
                                                          iy_8 = tc_f2i(gy_7);  // City.java:203
                                                          fx_7 = gx_7 - f32(ix_8);  // City.java:204
                                                          fy_7 = gy_7 - f32(iy_8);  // City.java:205
                                                          at_12 = (108000000i + (iy_8 * 6000i)) + ix_8;  // City.java:206
                                                          v1135 = 1.0f - fx_7;  // City.java:207
                                                          a_13 = (f32((photo[u32(at_12)] >> 16u) & 255i) * v1135) + (f32((photo[u32((at_12 + 1i))] >> 16u) & 255i) * fx_7);  // City.java:207
                                                          b_11 = (f32((photo[u32((at_12 + 6000i))] >> 16u) & 255i) * v1135) + (f32((photo[u32(((at_12 + 6000i) + 1i))] >> 16u) & 255i) * fx_7);  // City.java:208
                                                          d_1 = (((a_13 * (1.0f - fy_7)) + (b_11 * fy_7)) - 128.0f) * 0.0625f;
                                                        } else {
                                                          d_1 = -8.0f;
                                                        }
                                                        switch (0i) {
                                                        default: {
                                                          round_2 = high_2 * (0.55f + (0.45f * tc_fmax(0.0f, tc_fmin(1.0f, (-d_1) * 0.7f))));  // City.java:439
                                                          if (!((tc_isnan(d_1) || tc_isnan(0.0f)) || (d_1 >= 0.0f))) {
                                                            if (!(((thing_3 >> 26u) & 1i) != 0i)) {
                                                              if (!((tc_isnan(v831) || tc_isnan(round_2)) || (v831 >= round_2))) {
                                                                if (!((tc_isnan(v831) || tc_isnan((0.28f * high_2))) || (v831 <= (0.28f * high_2)))) {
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
                                                            h_14 = (((tc_f2i(v825 * 1.3f) * 31i) + tc_f2i((v831 * 1.3f) + 40.0f)) * 374761393i) + (tc_f2i(v827 * 1.3f) * 668265263i);  // City.java:56
                                                            h_15 = (h_14 ^ bitcast<i32>(bitcast<u32>(h_14) >> 13u)) * 1274126177i;  // City.java:57
                                                            if (!((tc_isnan((f32((h_15 ^ bitcast<i32>(bitcast<u32>(h_15) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.25f)) || ((f32((h_15 ^ bitcast<i32>(bitcast<u32>(h_15) >> 16u)) & 65535i) * 1.5258789e-5f) <= 0.25f))) {
                                                              h_16 = (((tc_f2i(v825 * 5.5f) * 31i) + tc_f2i((v831 * 5.5f) + 40.0f)) * 374761393i) + (tc_f2i(v827 * 5.5f) * 668265263i);  // City.java:56
                                                              h_17 = (h_16 ^ bitcast<i32>(bitcast<u32>(h_16) >> 13u)) * 1274126177i;  // City.java:57
                                                              if (!((tc_isnan((f32((h_17 ^ bitcast<i32>(bitcast<u32>(h_17) >> 16u)) & 65535i) * 1.5258789e-5f)) || tc_isnan(0.45f)) || ((f32((h_17 ^ bitcast<i32>(bitcast<u32>(h_17) >> 16u)) & 65535i) * 1.5258789e-5f) <= 0.45f))) {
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
                                                          glow[u32((3i * id))] = (-2.0f);  // City.java:565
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
                                              out_1 = v911;
                                              state_4 = state_3;
                                              found_12 = found_7;
                                              break;
                                            } else {
                                              out_1 = v911;
                                              state_4 = 1i;
                                              found_12 = best_13;
                                              break;
                                            }
                                          } else {
                                            switch (0i) {
                                            default: {
                                              if (!(layer_4 == 8i)) {
                                                switch (0i) {
                                                default: {
                                                  switch (0i) {
                                                  default: {
                                                    if (!(layer_4 == 0i)) {
                                                      if (layer_4 != 1i) {
                                                        if (layer_4 != 2i) {
                                                          if (!((tc_isnan(view[u32(((t0 + layer_4) - 3i))]) || tc_isnan(0.0f)) || (view[u32(((t0 + layer_4) - 3i))] <= 0.0f))) {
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
                                                      v932 = 0i;
                                                      jump = 3i; break;
                                                    }
                                                  }
                                                  }
                                                  if (jump == 3i) {
                                                    jump = 0i;
                                                    break;
                                                  }
                                                  v932 = 1i;
                                                }
                                                }
                                                if (v932 == 0i) {
                                                  best_10 = best_9;
                                                  break;
                                                }
                                              }
                                              what_2 = shapes[u32(((4i + (layer_4 * 9000000i)) + cell_1))];  // City.java:331
                                              if (what_2 == 0i) {
                                                found_11 = 1.0e9f;
                                              } else {
                                                v934 = what_2 <= 0i;  // City.java:333
                                                if (v934) {
                                                  what_3 = shapes[u32(((4i + (layer_4 * 9000000i)) + cell_1))];  // City.java:237
                                                  if (what_3 >= 0i) {
                                                    is_13 = what_3;
                                                  } else {
                                                    at_9 = (shapes[0u] - what_3) - 1i;  // City.java:240
                                                    is_11 = shapes[u32(at_9)];  // City.java:241
                                                    many_3 = shapes[u32((at_9 + 1i))];  // City.java:242
                                                    v1250 = cell_1 % 3000i;  // City.java:243
                                                    mx_1 = f32(v1250) + 0.513f;  // City.java:243
                                                    v1253 = cell_1 / 3000i;  // City.java:244
                                                    my_1 = f32(v1253) + 0.507f;  // City.java:244
                                                    dx_3 = x_4 - mx_1;  // City.java:245
                                                    dy_3 = y_4 - my_1;  // City.java:246
                                                    v1256 = at_9 + 2i;  // City.java:249
                                                    i_6 = 0i;
                                                    last_2 = 0.0f;
                                                    loop {
                                                      if (i_6 >= many_3) {
                                                        is_13 = is_11;
                                                        break;
                                                      } else {
                                                        wall_4 = shapes[u32((v1256 + i_6))];  // City.java:249
                                                        w_3 = shapes[2u] + (wall_4 * 7i);  // City.java:250
                                                        ax_3 = forms[u32(w_3)];  // City.java:251
                                                        ay_3 = forms[u32((w_3 + 1i))];  // City.java:252
                                                        bx_7 = forms[u32((w_3 + 2i))] - ax_3;  // City.java:253
                                                        by_7 = forms[u32((w_3 + 3i))] - ay_3;  // City.java:254
                                                        turn_3 = (bx_7 * dy_3) - (by_7 * dx_3);  // City.java:255
                                                        if (turn_3 == 0.0f) {
                                                          last_3 = last_2;
                                                          is_12 = is_11;
                                                        } else {
                                                          v1274 = mx_1 - ax_3;  // City.java:257
                                                          v1276 = my_1 - ay_3;  // City.java:257
                                                          s_3 = ((by_7 * v1274) - (bx_7 * v1276)) / turn_3;  // City.java:257
                                                          along_2 = ((dy_3 * v1274) - (dx_3 * v1276)) / turn_3;  // City.java:258
                                                          if ((tc_isnan(s_3) || tc_isnan(last_2)) || (s_3 <= last_2)) {
                                                            last_3 = last_2;
                                                            is_12 = is_11;
                                                          } else {
                                                            if ((tc_isnan(s_3) || tc_isnan(1.0f)) || (s_3 > 1.0f)) {
                                                              last_3 = last_2;
                                                              is_12 = is_11;
                                                            } else {
                                                              if ((tc_isnan(along_2) || tc_isnan(0.0f)) || (along_2 < 0.0f)) {
                                                                last_3 = last_2;
                                                                is_12 = is_11;
                                                              } else {
                                                                if ((tc_isnan(along_2) || tc_isnan(1.0f)) || (along_2 > 1.0f)) {
                                                                  last_3 = last_2;
                                                                  is_12 = is_11;
                                                                } else {
                                                                  v1288 = shapes[1u] + (2i * wall_4);  // City.java:261
                                                                  if ((tc_isnan(turn_3) || tc_isnan(0.0f)) || (turn_3 <= 0.0f)) {
                                                                    v1290 = 1i;
                                                                  } else {
                                                                    v1290 = 0i;
                                                                  }
                                                                  is_12 = shapes[u32((v1288 + v1290))];  // City.java:261
                                                                  last_3 = s_3;
                                                                }
                                                              }
                                                            }
                                                          }
                                                        }
                                                        i_6 = i_6 + 1i;  // City.java:248
                                                        last_2 = last_3;
                                                        is_11 = is_12;
                                                      }
                                                    }
                                                  }
                                                  now_4 = is_13;
                                                } else {
                                                  now_4 = what_2;
                                                }
                                                if (v934) {
                                                  at_10 = (shapes[0u] - what_2) - 1i;
                                                } else {
                                                  at_10 = 0i;
                                                }
                                                if (v934) {
                                                  many_4 = shapes[u32((at_10 + 1i))];
                                                } else {
                                                  many_4 = 0i;
                                                }
                                                v942 = at_10 + 2i;  // City.java:345
                                                v943 = layer_4 != 0i;  // City.java:97
                                                v944 = layer_4 != 1i;  // City.java:101
                                                v945 = layer_4 != 2i;  // City.java:103
                                                v946 = layer_4 != 8i;  // City.java:105
                                                v947 = layer_4 <= 2i;  // City.java:107
                                                step_2 = 0i;
                                                go_5 = 1i;
                                                a_8 = t_2;
                                                wall_5 = -1i;
                                                now_5 = now_4;
                                                before_3 = 0i;
                                                found_8 = 1.0e9f;
                                                loop {
                                                  if (step_2 >= 14i) {
                                                    found_11 = found_8;
                                                    break;
                                                  } else {
                                                    if (go_5 == 0i) {
                                                      found_11 = found_8;
                                                      break;
                                                    } else {
                                                      i_7 = 0i;
                                                      next_2 = v797;
                                                      through_2 = -1i;
                                                      left_5 = 0i;
                                                      loop {
                                                        if (i_7 >= many_4) {
                                                          break;
                                                        } else {
                                                          switch (0i) {
                                                          default: {
                                                            one_3 = shapes[u32((v942 + i_7))];  // City.java:345
                                                            w_4 = shapes[2u] + (one_3 * 7i);  // City.java:346
                                                            ax_4 = v843 - forms[u32(w_4)];  // City.java:347
                                                            ay_4 = v1230 - forms[u32((w_4 + 1i))];  // City.java:348
                                                            bx_8 = forms[u32((w_4 + 2i))] - forms[u32(w_4)];  // City.java:349
                                                            by_8 = forms[u32((w_4 + 3i))] - forms[u32((w_4 + 1i))];  // City.java:350
                                                            turn_4 = (bx_8 * ey_1) - (by_8 * view_val);  // City.java:351
                                                            if (turn_4 == 0.0f) {
                                                              next_3 = next_2;
                                                              through_3 = through_2;
                                                              left_7 = left_5;
                                                            } else {
                                                              s_4 = ((by_8 * ax_4) - (bx_8 * ay_4)) / turn_4;  // City.java:353
                                                              if (!(s_4 > a_8)) {
                                                                if ((tc_isnan(s_4) || tc_isnan(a_8)) || (s_4 != a_8)) {
                                                                  next_3 = next_2;
                                                                  through_3 = through_2;
                                                                  left_7 = left_5;
                                                                  break;
                                                                } else {
                                                                  if (one_3 <= wall_5) {
                                                                    next_3 = next_2;
                                                                    through_3 = through_2;
                                                                    left_7 = left_5;
                                                                    break;
                                                                  }
                                                                }
                                                              }
                                                              if ((tc_isnan(s_4) || tc_isnan(next_2)) || (s_4 >= next_2)) {
                                                                next_3 = next_2;
                                                                through_3 = through_2;
                                                                left_7 = left_5;
                                                              } else {
                                                                if ((tc_isnan(abs(bx_8)) || tc_isnan(abs(by_8))) || (abs(bx_8) <= abs(by_8))) {
                                                                  along_3 = (ay_4 + (s_4 * ey_1)) / by_8;
                                                                } else {
                                                                  along_3 = (ax_4 + (s_4 * view_val)) / bx_8;
                                                                }
                                                                if ((tc_isnan(along_3) || tc_isnan((-1.0e-4f))) || (along_3 < (-1.0e-4f))) {
                                                                  next_3 = next_2;
                                                                  through_3 = through_2;
                                                                  left_7 = left_5;
                                                                } else {
                                                                  if ((tc_isnan(along_3) || tc_isnan(1.0001f)) || (along_3 > 1.0001f)) {
                                                                    next_3 = next_2;
                                                                    through_3 = through_2;
                                                                    left_7 = left_5;
                                                                  } else {
                                                                    if ((tc_isnan(turn_4) || tc_isnan(0.0f)) || (turn_4 <= 0.0f)) {
                                                                      left_6 = 0i;
                                                                    } else {
                                                                      left_6 = 1i;
                                                                    }
                                                                    next_3 = s_4;
                                                                    through_3 = one_3;
                                                                    left_7 = left_6;
                                                                  }
                                                                }
                                                              }
                                                            }
                                                          }
                                                          }
                                                          i_7 = i_7 + 1i;  // City.java:344
                                                          next_2 = next_3;
                                                          through_2 = through_3;
                                                          left_5 = left_7;
                                                        }
                                                      }
                                                      if (now_5 <= 0i) {
                                                        go_7 = go_5;
                                                        found_10 = found_8;
                                                      } else {
                                                        switch (0i) {
                                                        default: {
                                                          r_1 = now_5 * 17i;  // City.java:91
                                                          max_5 = tc_fmax(0.0f, tc_fmin(1.0f, (view[u32((t0 + 6i))] - (forms[u32((r_1 + 13i))] * 10.5f)) / 90.0f));  // City.java:43
                                                          v1012 = (max_5 * max_5) * (3.0f - (2.0f * max_5));  // City.java:52
                                                          year_1 = view[u32((t0 + 5i))];  // City.java:93
                                                          step_3 = forms[u32((r_1 + 14i))];  // City.java:94
                                                          came_1 = forms[u32((r_1 + 15i))];  // City.java:95
                                                          if (!v943) {
                                                            if (!((tc_isnan(step_3) || tc_isnan(0.0f)) || (step_3 <= 0.0f))) {
                                                              v1296 = step_3 - tc_fmin(4.0f, step_3);  // City.java:98
                                                              max_6 = tc_fmax(0.0f, tc_fmin(1.0f, (year_1 - v1296) / (step_3 - v1296)));  // City.java:43
                                                              is_14 = (max_6 * max_6) * (3.0f - (2.0f * max_6));
                                                              break;
                                                            }
                                                          }
                                                          if (!v943) {
                                                            if (!((tc_isnan(came_1) || tc_isnan(0.0f)) || (came_1 <= 0.0f))) {
                                                              v1307 = came_1 - 1.0f;  // City.java:100
                                                              max_7 = tc_fmax(0.0f, tc_fmin(1.0f, (year_1 - v1307) / (came_1 - v1307)));  // City.java:43
                                                              is_14 = v1012 * ((max_7 * max_7) * (3.0f - (2.0f * max_7)));  // City.java:100
                                                              break;
                                                            }
                                                          }
                                                          if (v944) {
                                                            if (v945) {
                                                              if (v946) {
                                                                if (v947) {
                                                                  is_14 = v1012;
                                                                } else {
                                                                  is_14 = view[u32(((t0 + layer_4) - 3i))] * (1.0f - v1012);  // City.java:108
                                                                }
                                                              } else {
                                                                is_14 = view[u32((t0 + 8i))];  // City.java:106
                                                              }
                                                            } else {
                                                              is_14 = view[u32((t0 + 7i))];  // City.java:104
                                                            }
                                                          } else {
                                                            v1317 = came_1 - 1.0f;  // City.java:102
                                                            max_8 = tc_fmax(0.0f, tc_fmin(1.0f, (year_1 - v1317) / (came_1 - v1317)));  // City.java:43
                                                            is_14 = v1012 * (1.0f - ((max_8 * max_8) * (3.0f - (2.0f * max_8))));  // City.java:102
                                                          }
                                                        }
                                                        }
                                                        if ((tc_isnan(is_14) || tc_isnan(0.002f)) || (is_14 <= 0.002f)) {
                                                          go_7 = go_5;
                                                          found_10 = found_8;
                                                        } else {
                                                          x_5 = v843 - forms[u32((r_1 + 3i))];  // City.java:308
                                                          y_5 = v1230 - forms[u32((r_1 + 4i))];  // City.java:309
                                                          z_5 = v574 - forms[u32((r_1 + 12i))];  // City.java:310
                                                          steep_3 = forms[u32((r_1 + 5i))];  // City.java:290
                                                          if ((tc_isnan(steep_3) || tc_isnan(0.0f)) || (steep_3 != 0.0f)) {
                                                            if ((tc_isnan(steep_3) || tc_isnan(0.0f)) || (steep_3 <= 0.0f)) {
                                                              v1356 = 3i;
                                                            } else {
                                                              v1356 = 4i;
                                                            }
                                                          } else {
                                                            v1356 = 1i;
                                                          }
                                                          k_4 = 0i;
                                                          b_7 = next_2;
                                                          a_9 = a_8;
                                                          loop {
                                                            if (k_4 >= v1356) {
                                                              break;
                                                            } else {
                                                              steep_4 = forms[u32((r_1 + 5i))];  // City.java:271
                                                              forms_val_3 = forms[u32(r_1)];  // City.java:272
                                                              if ((tc_isnan(steep_4) || tc_isnan(0.0f)) || (steep_4 != 0.0f)) {
                                                                cos_2 = forms[u32((r_1 + 6i))];  // City.java:276
                                                                sin_2 = forms[u32((r_1 + 7i))];  // City.java:277
                                                                u_2 = (x_5 * cos_2) + (y_5 * sin_2);  // City.java:278
                                                                v_2 = (y_5 * cos_2) - (x_5 * sin_2);  // City.java:279
                                                                if ((tc_isnan(steep_4) || tc_isnan(0.0f)) || (steep_4 <= 0.0f)) {
                                                                  if (k_4 != 2i) {
                                                                    v1385 = -steep_4;  // City.java:283
                                                                    forms_val_4 = forms[u32((r_1 + 1i))];  // City.java:283
                                                                    if (k_4 != 0i) {
                                                                      v1389 = -v_2;
                                                                    } else {
                                                                      v1389 = v_2;
                                                                    }
                                                                    v1392 = v1385 * (forms_val_4 + v1389);
                                                                  } else {
                                                                    v1392 = forms[u32((r_1 + 2i))];
                                                                  }
                                                                  h_11 = forms_val_3 + v1392;  // City.java:283
                                                                } else {
                                                                  if (k_4 != 0i) {
                                                                    if (k_4 != 1i) {
                                                                      if (k_4 != 2i) {
                                                                        v1381 = -v_2;
                                                                      } else {
                                                                        v1381 = v_2;
                                                                      }
                                                                    } else {
                                                                      v1381 = -u_2;
                                                                    }
                                                                  } else {
                                                                    v1381 = u_2;
                                                                  }
                                                                  h_11 = forms_val_3 - (steep_4 * v1381);  // City.java:281
                                                                }
                                                              } else {
                                                                h_11 = forms_val_3 + ((forms[u32((r_1 + 1i))] * x_5) + (forms[u32((r_1 + 2i))] * y_5));  // City.java:274
                                                              }
                                                              above_1 = z_5 - (is_14 * h_11);  // City.java:315
                                                              steep_5 = forms[u32((r_1 + 5i))];  // City.java:271
                                                              h_12 = forms[u32(r_1)] * 0.0f;  // City.java:272
                                                              if ((tc_isnan(steep_5) || tc_isnan(0.0f)) || (steep_5 != 0.0f)) {
                                                                cos_3 = forms[u32((r_1 + 6i))];  // City.java:276
                                                                sin_3 = forms[u32((r_1 + 7i))];  // City.java:277
                                                                u_3 = (view_val * cos_3) + (ey_1 * sin_3);  // City.java:278
                                                                v_3 = (ey_1 * cos_3) - (view_val * sin_3);  // City.java:279
                                                                if ((tc_isnan(steep_5) || tc_isnan(0.0f)) || (steep_5 <= 0.0f)) {
                                                                  if (k_4 != 2i) {
                                                                    v1620 = -steep_5;  // City.java:283
                                                                    v1622 = forms[u32((r_1 + 1i))] * 0.0f;  // City.java:283
                                                                    if (k_4 != 0i) {
                                                                      v1625 = -v_3;
                                                                    } else {
                                                                      v1625 = v_3;
                                                                    }
                                                                    v1628 = v1620 * (v1622 + v1625);
                                                                  } else {
                                                                    v1628 = forms[u32((r_1 + 2i))] * 0.0f;
                                                                  }
                                                                  h_13 = h_12 + v1628;  // City.java:283
                                                                } else {
                                                                  if (k_4 != 0i) {
                                                                    if (k_4 != 1i) {
                                                                      if (k_4 != 2i) {
                                                                        v1615 = -v_3;
                                                                      } else {
                                                                        v1615 = v_3;
                                                                      }
                                                                    } else {
                                                                      v1615 = -u_3;
                                                                    }
                                                                  } else {
                                                                    v1615 = u_3;
                                                                  }
                                                                  h_13 = h_12 - (steep_5 * v1615);  // City.java:281
                                                                }
                                                              } else {
                                                                h_13 = h_12 + ((forms[u32((r_1 + 1i))] * view_val) + (forms[u32((r_1 + 2i))] * ey_1));  // City.java:274
                                                              }
                                                              rise_1 = view_val_2 - (is_14 * h_13);  // City.java:316
                                                              if ((tc_isnan(abs(rise_1)) || tc_isnan(1.0e-7f)) || (abs(rise_1) >= 1.0e-7f)) {
                                                                if ((tc_isnan(rise_1) || tc_isnan(0.0f)) || (rise_1 >= 0.0f)) {
                                                                  b_9 = tc_fmin(b_7, (-above_1) / rise_1);  // City.java:322
                                                                  a_10 = a_9;
                                                                } else {
                                                                  a_10 = tc_fmax(a_9, (-above_1) / rise_1);  // City.java:320
                                                                  b_9 = b_7;
                                                                }
                                                              } else {
                                                                if ((tc_isnan(above_1) || tc_isnan(0.0f)) || (above_1 <= 0.0f)) {
                                                                  b_8 = b_7;
                                                                } else {
                                                                  b_8 = -1.0f;
                                                                }
                                                                b_9 = b_8;
                                                                a_10 = a_9;
                                                              }
                                                              k_4 = k_4 + 1i;  // City.java:314
                                                              b_7 = b_9;
                                                              a_9 = a_10;
                                                            }
                                                          }
                                                          if ((tc_isnan(a_9) || tc_isnan(b_7)) || (a_9 > b_7)) {
                                                            v1343 = 1.0e9f;
                                                          } else {
                                                            v1343 = a_9;
                                                          }
                                                          if ((tc_isnan(v1343) || tc_isnan(best_9)) || (v1343 >= best_9)) {
                                                            found_9 = found_8;
                                                          } else {
                                                            glow[u32((3i * id))] = f32((now_5 * 9i) + layer_4);  // City.java:370
                                                            if ((tc_isnan(v1343) || tc_isnan(a_8)) || (v1343 > a_8)) {
                                                              v1035 = -1.0f;
                                                            } else {
                                                              v1035 = f32(wall_5);
                                                            }
                                                            glow[u32(((3i * id) + 1i))] = v1035;  // City.java:371
                                                            glow[u32(((3i * id) + 2i))] = f32(before_3);  // City.java:372
                                                            found_9 = v1343;
                                                          }
                                                          if ((tc_isnan(v1343) || tc_isnan(1.0e9f)) || (v1343 != 1.0e9f)) {
                                                            go_6 = 0i;
                                                          } else {
                                                            go_6 = 1i;
                                                          }
                                                          go_7 = go_6;
                                                          found_10 = found_9;
                                                        }
                                                      }
                                                      if (through_2 >= 0i) {
                                                        pair_1 = shapes[1u] + (2i * through_2);  // City.java:380
                                                        v1041 = left_5 == 0i;  // City.java:381
                                                        if (v1041) {
                                                          v1042 = 1i;
                                                        } else {
                                                          v1042 = 0i;
                                                        }
                                                        now_6 = shapes[u32((pair_1 + v1042))];  // City.java:381
                                                        if (v1041) {
                                                          v1045 = 0i;
                                                        } else {
                                                          v1045 = 1i;
                                                        }
                                                        switch (0i) {
                                                        default: {
                                                          before_4 = shapes[u32((pair_1 + v1045))];  // City.java:382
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
                                                        a_11 = next_2;
                                                        wall_6 = through_2;
                                                        now_7 = now_6;
                                                        before_5 = before_4;
                                                      } else {
                                                        go_9 = 0i;
                                                        a_11 = a_8;
                                                        wall_6 = wall_5;
                                                        now_7 = now_5;
                                                        before_5 = before_3;
                                                      }
                                                      step_2 = step_2 + 1i;  // City.java:340
                                                      go_5 = go_9;
                                                      a_8 = a_11;
                                                      wall_5 = wall_6;
                                                      now_5 = now_7;
                                                      before_3 = before_5;
                                                      found_8 = found_10;
                                                    }
                                                  }
                                                }
                                              }
                                              best_10 = tc_fmin(best_9, found_11);  // City.java:556
                                            }
                                            }
                                            layer_4 = layer_4 + 1i;  // City.java:554
                                            best_9 = best_10;
                                          }
                                        }
                                      }
                                    }
                                  }
                                  t_3 = t_2 + out_1;  // City.java:576
                                  state_5 = state_4;
                                  found_13 = found_12;
                                  jump = 4i; break;
                                }
                              }
                            }
                          }
                        }
                      }
                      }
                      if (jump == 4i) {
                        jump = 0i;
                        break;
                      }
                      state_5 = 2i;
                      t_3 = t_2;
                      found_13 = found_7;
                    }
                    }
                    i_5 = i_5 + 1i;  // City.java:530
                    state_3 = state_5;
                    t_2 = t_3;
                    found_7 = found_13;
                  }
                }
              }
              if (state_3 != 1i) {
                v838 = -t_2;
              } else {
                v838 = tc_fmax(found_7, 0.001f);
              }
              if ((tc_isnan(v838) || tc_isnan(0.0f)) || (v838 <= 0.0f)) {
                sun_1 = sun;
              } else {
                sun_1 = 0.0f;
              }
            }
            sun_2 = sun_1 * (1.15f + (0.20000005f * day));  // City.java:1613
            r_2 = cr_1 * ((0.75f * v1591) + (1.45f * sun_2));  // City.java:1614
            g = cg_1 * ((0.75f * v1594) + (1.33f * sun_2));  // City.java:1615
            b_12 = cb_1 * ((0.75f * v1598) + (1.12f * sun_2));  // City.java:1616
          } else {
            toward = tc_fmax(0.0f, ((dx_1 * view[22u]) + (dy_1 * view[23u])) + (dz_1 * view[24u]));  // City.java:1564
            if ((tc_isnan(dz_1) || tc_isnan((-0.02f))) || (dz_1 >= (-0.02f))) {
              bright = 1.15f + (((0.5f * toward) * toward) * toward);
            } else {
              bright = 0.45f;
            }
            r_2 = v1591 * bright;  // City.java:1566
            g = v1594 * bright;  // City.java:1567
            b_12 = v1598 * bright;  // City.java:1568
          }
          many_5 = tc_fmin(view[99u], many) + 1.0f;  // City.java:1618
          part = 1.0f / many_5;  // City.java:1619
          r_3 = keepR + ((r_2 - keepR) * part);
          g_1 = keepG + ((g - keepG) * part);
          b_13 = keepB + ((b_12 - keepB) * part);
          many_6 = many_5;
        }
      }
    }
    }
    glow[u32(to)] = r_3;  // City.java:1629
    glow[u32((to + 1i))] = g_1;  // City.java:1630
    glow[u32((to + 2i))] = b_13;  // City.java:1631
    glow[u32((to + 3i))] = many_6;  // City.java:1632
    glow[u32((to + 4i))] = near;  // City.java:1633
    glow[u32((to + 5i))] = faces;  // City.java:1634
  }
}
