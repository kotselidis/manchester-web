// 00be01c9db0bf6ff
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 4>;
@group(0) @binding(2) var<storage, read_write> view: array<f32>;
@group(0) @binding(3) var<storage, read_write> glow: array<f32>;
@group(0) @binding(4) var<storage, read_write> soft: array<f32>;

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

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn City_soften(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var from_: i32 = bitcast<i32>(tc_args[3][0]);
  var step_: i32 = bitcast<i32>(tc_args[3][1]);
  var id: i32;
  var wide: i32;
  var tall: i32;
  var v150: i32;
  var v151: i32;
  var near: f32;
  var faces: f32;
  var v161: bool;
  var v21: i32;
  var to: i32;
  var v26: i32;
  var v33: f32;
  var v39: f32;
  var v43: f32;
  var x: i32;
  var y: i32;
  var v45: i32;
  var v48: i32;
  var a: f32;
  var b: f32;
  var v182: f32;
  var v50: i32;
  var v53: i32;
  var a_1: f32;
  var b_1: f32;
  var v204: f32;
  var v205: bool;
  var j: i32;
  var r: f32;
  var g: f32;
  var b_2: f32;
  var sum: f32;
  var v56: i32;
  var cy: i32;
  var v57: bool;
  var v58: bool;
  var v59: i32;
  var v61: f32;
  var v62: i32;
  var i: i32;
  var r_1: f32;
  var g_1: f32;
  var b_3: f32;
  var sum_1: f32;
  var v64: i32;
  var cx: i32;
  var at: i32;
  var v68: i32;
  var other: f32;
  var v72: i32;
  var off: f32;
  var w: f32;
  var v111: i32;
  var read_: i32;
  var v118: f32;
  var r_2: f32;
  var v126: f32;
  var g_2: f32;
  var v134: f32;
  var r_3: f32;
  var g_3: f32;
  var b_4: f32;
  var sum_2: f32;
  var sum_3: f32;
  var r_4: f32;
  var g_4: f32;
  var b_5: f32;
  var v137: bool;
  var v139: f32;
  var v143: f32;
  var v147: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // City.java:1640
  wide = tc_f2i(view[33u]) / 2i;  // City.java:1641
  tall = tc_f2i(view[34u]) / 2i;  // City.java:1642
  if (!(id >= (wide * tall))) {
    if ((tc_f2i(view[98u]) & 1i) != 0i) {
      v150 = 2721600i;
    } else {
      v150 = 0i;
    }
    v151 = 1360800i + v150;  // City.java:1446
    near = glow[u32(((v151 + (6i * id)) + 4i))];  // City.java:1645
    faces = glow[u32(((v151 + (6i * id)) + 5i))];  // City.java:1646
    v161 = from_ != 0i;  // City.java:1648
    if (v161) {
      if (from_ != 1i) {
        v21 = 0i;
      } else {
        v21 = 1360800i;
      }
    } else {
      v21 = 0i;
    }
    to = v21 + (3i * id);  // City.java:1648
    if ((tc_isnan(faces) || tc_isnan(0.0f)) || (faces <= 0.0f)) {
      sum_3 = 0.0f;
      r_4 = 0.0f;
      g_4 = 0.0f;
      b_5 = 0.0f;
    } else {
      v26 = tc_f2i(faces);  // City.java:1436
      v33 = (f32((v26 >> 16u) & 255i) - 127.0f) / 127.0f;  // City.java:1436
      v39 = (f32((v26 >> 8u) & 255i) - 127.0f) / 127.0f;  // City.java:1436
      v43 = (f32(v26 & 255i) - 127.0f) / 127.0f;  // City.java:1436
      x = id % wide;  // City.java:1657
      y = id / wide;  // City.java:1658
      if (x <= 0i) {
        v45 = 0i;
      } else {
        v45 = 1i;
      }
      if (x >= (wide - 1i)) {
        v48 = 0i;
      } else {
        v48 = 1i;
      }
      if (v45 == 0i) {
        a = 1.0e9f;
      } else {
        a = near - glow[u32(((v151 + (6i * (id - 1i))) + 4i))];
      }
      if (v48 == 0i) {
        b = 1.0e9f;
      } else {
        b = glow[u32(((v151 + (6i * (id + 1i))) + 4i))] - near;
      }
      if ((tc_isnan(abs(a)) || tc_isnan(abs(b))) || (abs(a) >= abs(b))) {
        v182 = b;
      } else {
        v182 = a;
      }
      if (y <= 0i) {
        v50 = 0i;
      } else {
        v50 = 1i;
      }
      if (y >= (tall - 1i)) {
        v53 = 0i;
      } else {
        v53 = 1i;
      }
      if (v50 == 0i) {
        a_1 = 1.0e9f;
      } else {
        a_1 = near - glow[u32(((v151 + (6i * (id - wide))) + 4i))];
      }
      if (v53 == 0i) {
        b_1 = 1.0e9f;
      } else {
        b_1 = glow[u32(((v151 + (6i * (id + wide))) + 4i))] - near;
      }
      if ((tc_isnan(abs(a_1)) || tc_isnan(abs(b_1))) || (abs(a_1) >= abs(b_1))) {
        v204 = b_1;
      } else {
        v204 = a_1;
      }
      v205 = from_ != 1i;  // City.java:1672
      j = -2i;
      r = 0.0f;
      g = 0.0f;
      b_2 = 0.0f;
      sum = 0.0f;
      loop {
        if (j > 2i) {
          break;
        } else {
          v56 = j * step_;  // City.java:1665
          cy = y + v56;  // City.java:1665
          v57 = cy < 0i;  // City.java:1666
          v58 = cy >= tall;  // City.java:1666
          v59 = cy * wide;  // City.java:1667
          v61 = f32(v56) * v204;  // City.java:1670
          v62 = j * j;  // City.java:1671
          i = -2i;
          r_1 = r;
          g_1 = g;
          b_3 = b_2;
          sum_1 = sum;
          loop {
            if (i > 2i) {
              break;
            } else {
              v64 = i * step_;  // City.java:1664
              cx = x + v64;  // City.java:1664
              if (cx < 0i) {
                r_3 = r_1;
                g_3 = g_1;
                b_4 = b_3;
                sum_2 = sum_1;
              } else {
                if (v57) {
                  r_3 = r_1;
                  g_3 = g_1;
                  b_4 = b_3;
                  sum_2 = sum_1;
                } else {
                  if (cx >= wide) {
                    r_3 = r_1;
                    g_3 = g_1;
                    b_4 = b_3;
                    sum_2 = sum_1;
                  } else {
                    if (v58) {
                      r_3 = r_1;
                      g_3 = g_1;
                      b_4 = b_3;
                      sum_2 = sum_1;
                    } else {
                      at = v59 + cx;  // City.java:1667
                      v68 = v151 + (6i * at);  // City.java:1668
                      other = glow[u32((v68 + 5i))];  // City.java:1668
                      if ((tc_isnan(other) || tc_isnan(0.0f)) || (other <= 0.0f)) {
                        r_3 = r_1;
                        g_3 = g_1;
                        b_4 = b_3;
                        sum_2 = sum_1;
                      } else {
                        v72 = tc_f2i(other);  // City.java:1436
                        if ((tc_isnan((((((f32((v72 >> 16u) & 255i) - 127.0f) / 127.0f) * v33) + (((f32((v72 >> 8u) & 255i) - 127.0f) / 127.0f) * v39)) + (((f32(v72 & 255i) - 127.0f) / 127.0f) * v43))) || tc_isnan(0.9f)) || ((((((f32((v72 >> 16u) & 255i) - 127.0f) / 127.0f) * v33) + (((f32((v72 >> 8u) & 255i) - 127.0f) / 127.0f) * v39)) + (((f32(v72 & 255i) - 127.0f) / 127.0f) * v43)) <= 0.9f)) {
                          r_3 = r_1;
                          g_3 = g_1;
                          b_4 = b_3;
                          sum_2 = sum_1;
                        } else {
                          off = abs(((glow[u32((v68 + 4i))] - near) - (f32(v64) * v182)) - v61) / near;  // City.java:1670
                          w = exp(((-0.35f) * f32((i * i) + v62)) - (off * 45.0f));  // City.java:1671
                          if (v161) {
                            if (v205) {
                              v111 = 1360800i;
                            } else {
                              v111 = 0i;
                            }
                            read_ = v111 + (3i * at);
                          } else {
                            read_ = v68;
                          }
                          if (v161) {
                            v118 = soft[u32(read_)];
                          } else {
                            v118 = glow[u32(read_)];
                          }
                          r_2 = r_1 + (w * v118);  // City.java:1673
                          if (v161) {
                            v126 = soft[u32((read_ + 1i))];
                          } else {
                            v126 = glow[u32((read_ + 1i))];
                          }
                          g_2 = g_1 + (w * v126);  // City.java:1674
                          if (v161) {
                            v134 = soft[u32((read_ + 2i))];
                          } else {
                            v134 = glow[u32((read_ + 2i))];
                          }
                          b_4 = b_3 + (w * v134);  // City.java:1675
                          sum_2 = sum_1 + w;  // City.java:1676
                          r_3 = r_2;
                          g_3 = g_2;
                        }
                      }
                    }
                  }
                }
              }
              i = i + 1i;  // City.java:1663
              r_1 = r_3;
              g_1 = g_3;
              b_3 = b_4;
              sum_1 = sum_2;
            }
          }
          j = j + 1i;  // City.java:1662
          r = r_1;
          g = g_1;
          b_2 = b_3;
          sum = sum_1;
        }
      }
      sum_3 = tc_fmax(sum, 1.0e-6f);  // City.java:1681
      r_4 = r;
      g_4 = g;
      b_5 = b_2;
    }
    v137 = (tc_isnan(sum_3) || tc_isnan(0.0f)) || (sum_3 <= 0.0f);  // City.java:1683
    if (v137) {
      v139 = 0.0f;
    } else {
      v139 = r_4 / sum_3;
    }
    soft[u32(to)] = v139;  // City.java:1683
    if (v137) {
      v143 = 0.0f;
    } else {
      v143 = g_4 / sum_3;
    }
    soft[u32((to + 1i))] = v143;  // City.java:1684
    if (v137) {
      v147 = 0.0f;
    } else {
      v147 = b_5 / sum_3;
    }
    soft[u32((to + 2i))] = v147;  // City.java:1685
  }
}
