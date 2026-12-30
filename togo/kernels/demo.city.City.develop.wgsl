// 2f055886d05e2b6d
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> view: array<f32>;
@group(0) @binding(3) var<storage, read_write> light: array<f32>;
@group(0) @binding(4) var<storage, read_write> depth: array<f32>;
@group(0) @binding(5) var<storage, read_write> sum: array<f32>;
@group(0) @binding(6) var<storage, read_write> picture: array<i32>;

fn tc_isnan(x: f32) -> bool {
  return (bitcast<u32>(x) & 0x7fffffffu) > 0x7f800000u;
}

fn tc_f2i(x: f32) -> i32 {
  if (tc_isnan(x)) { return 0i; }
  if (x >= 2147483648.0f) { return 2147483647i; }
  if (x <= -2147483648.0f) { return -2147483647i - 1i; }
  return i32(x);
}

fn tc_fmin(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) | bitcast<u32>(b)); }
  return select(b, a, a < b);
}

fn tc_fmax(a: f32, b: f32) -> f32 {
  if (tc_isnan(a)) { return a; }
  if (tc_isnan(b)) { return b; }
  if (a == b) { return bitcast<f32>(bitcast<u32>(a) & bitcast<u32>(b)); }
  return select(b, a, a > b);
}

fn tc_pow(x: f32, y: f32) -> f32 {
  if (y == 0.0f) { return 1.0f; }
  if (x >= 0.0f || floor(y) != y) { return pow(x, y); }
  let p = pow(-x, y);
  return select(p, -p, abs(y) < 16777216.0f && (i32(y) & 1i) == 1i);
}

@compute @workgroup_size(tc_local_x, tc_local_y, tc_local_z)
fn City_develop(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  var wide: i32;
  var tall: i32;
  var v6: i32;
  var x: i32;
  var y: i32;
  var d: f32;
  var v10: bool;
  var a: f32;
  var b: f32;
  var c: f32;
  var e: f32;
  var v32: f32;
  var bend: f32;
  var line: f32;
  var many: f32;
  var sqrt_: f32;
  var v101: i32;
  var sqrt_1: f32;
  var v119: i32;
  var sqrt_2: f32;
  var sqrt_3: f32;
  var sqrt_4: f32;
  var most: f32;
  var range: f32;
  var sqrt_5: f32;
  var sqrt_6: f32;
  var sqrt_7: f32;
  var sqrt_8: f32;
  var v392: f32;
  var v393: f32;
  var flat: i32;
  var v422: bool;
  var one: f32;
  var two: f32;
  var abs_: f32;
  var abs_1: f32;
  var first: i32;
  var v428: i32;
  var v429: bool;
  var v431: i32;
  var across: i32;
  var along: i32;
  var v433: f32;
  var half_: f32;
  var enough: f32;
  var last: i32;
  var way: i32;
  var all: f32;
  var best: f32;
  var ends: f32;
  var i: i32;
  var end: f32;
  var far: i32;
  var at: i32;
  var end_1: f32;
  var i_1: i32;
  var v485: f32;
  var all_1: f32;
  var best_1: f32;
  var ends_1: f32;
  var v488: i32;
  var v490: i32;
  var part: f32;
  var max_: f32;
  var soft: f32;
  var part_1: f32;
  var v517: f32;
  var v518: f32;
  var v520: f32;
  var is: f32;
  var is_1: f32;
  var beside: f32;
  var abs_2: f32;
  var v187: bool;
  var v193: i32;
  var other: i32;
  var beside_1: f32;
  var v200: f32;
  var v212: f32;
  var edge: f32;
  var v225: i32;
  var v226: bool;
  var v227: i32;
  var v228: bool;
  var v231: bool;
  var v233: bool;
  var v234: i32;
  var v235: i32;
  var v237: i32;
  var v239: i32;
  var v240: f32;
  var v241: bool;
  var v242: f32;
  var k: i32;
  var v: f32;
  var mean: f32;
  var v_1: f32;
  var v_2: f32;
  var before: f32;
  var v_3: f32;
  var v_4: f32;
  var is_2: f32;
  var sqrt_9: f32;
  var v_5: f32;
  var is_3: f32;
  var sqrt_10: f32;
  var v_6: f32;
  var is_4: f32;
  var sqrt_11: f32;
  var gray: f32;
  var most_1: f32;
  var full: f32;
  var more: f32;
  var k_1: i32;
  var color: i32;
  var v297: f32;
  var max_1: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // City.java:1812
  wide = tc_f2i(view[33u]);  // City.java:1813
  tall = tc_f2i(view[34u]);  // City.java:1814
  v6 = wide * tall;  // City.java:1815
  if (!(id >= v6)) {
    x = id % wide;  // City.java:1816
    y = id / wide;  // City.java:1817
    d = depth[u32(id)];  // City.java:1819
    v10 = x <= 0i;  // City.java:1820
    if (v10) {
      line = 0.0f;
    } else {
      if (y <= 0i) {
        line = 0.0f;
      } else {
        if (x >= (wide - 1i)) {
          line = 0.0f;
        } else {
          if (y >= (tall - 1i)) {
            line = 0.0f;
          } else {
            a = depth[u32((id - 1i))];  // City.java:1821
            b = depth[u32((id + 1i))];  // City.java:1822
            c = depth[u32((id - wide))];  // City.java:1823
            e = depth[u32((id + wide))];  // City.java:1824
            if ((tc_isnan(tc_fmin(d, tc_fmin(tc_fmin(a, b), tc_fmin(c, e)))) || tc_isnan(0.0f)) || (tc_fmin(d, tc_fmin(tc_fmin(a, b), tc_fmin(c, e))) < 0.0f)) {
              line = 0.0f;
            } else {
              v32 = 2.0f * d;  // City.java:1826
              bend = tc_fmax(abs((a + b) - v32), abs((c + e) - v32));  // City.java:1826
              line = ((tc_fmax(0.0f, tc_fmin(1.0f, ((bend / tc_fmax(d, 1.0e-5f)) - 0.006f) * 90.0f)) * (0.6f + ((-0.38000003f) * view[48u]))) * (1.0f - view[17u])) * (1.0f - (0.85f * view[30u]));  // City.java:1827
            }
          }
        }
      }
    }
    switch (0i) {
    default: {
      many = view[16u];  // City.java:1830
      if (!((tc_isnan(many) || tc_isnan(2.0f)) || (many >= 2.0f))) {
        if (!(x <= 1i)) {
          if (!(y <= 1i)) {
            if (!(x >= (wide - 2i))) {
              if (!(y >= (tall - 2i))) {
                sqrt_ = sqrt(tc_fmax(0.0f, tc_fmin(1.0f, ((0.3f * light[u32((3i * id))]) + (0.6f * light[u32(((3i * id) + 1i))])) + (0.1f * light[u32(((3i * id) + 2i))]))));  // City.java:1752
                v101 = id - wide;  // City.java:1758
                sqrt_1 = sqrt(tc_fmax(0.0f, tc_fmin(1.0f, ((0.3f * light[u32((3i * v101))]) + (0.6f * light[u32(((3i * v101) + 1i))])) + (0.1f * light[u32(((3i * v101) + 2i))]))));  // City.java:1752
                v119 = id + wide;  // City.java:1759
                sqrt_2 = sqrt(tc_fmax(0.0f, tc_fmin(1.0f, ((0.3f * light[u32((3i * v119))]) + (0.6f * light[u32(((3i * v119) + 1i))])) + (0.1f * light[u32(((3i * v119) + 2i))]))));  // City.java:1752
                sqrt_3 = sqrt(tc_fmax(0.0f, tc_fmin(1.0f, ((0.3f * light[u32((3i * (id - 1i)))]) + (0.6f * light[u32(((3i * (id - 1i)) + 1i))])) + (0.1f * light[u32(((3i * (id - 1i)) + 2i))]))));  // City.java:1752
                sqrt_4 = sqrt(tc_fmax(0.0f, tc_fmin(1.0f, ((0.3f * light[u32((3i * (id + 1i)))]) + (0.6f * light[u32(((3i * (id + 1i)) + 1i))])) + (0.1f * light[u32(((3i * (id + 1i)) + 2i))]))));  // City.java:1752
                most = tc_fmax(sqrt_, tc_fmax(tc_fmax(sqrt_1, sqrt_2), tc_fmax(sqrt_3, sqrt_4)));  // City.java:1762
                range = most - tc_fmin(sqrt_, tc_fmin(tc_fmin(sqrt_1, sqrt_2), tc_fmin(sqrt_3, sqrt_4)));  // City.java:1763
                if ((tc_isnan(range) || tc_isnan(tc_fmax(0.04f, 0.12f * most))) || (range <= tc_fmax(0.04f, 0.12f * most))) {
                  is_1 = 0.0f;
                } else {
                  sqrt_5 = sqrt(tc_fmax(0.0f, tc_fmin(1.0f, ((0.3f * light[u32((3i * (v101 - 1i)))]) + (0.6f * light[u32(((3i * (v101 - 1i)) + 1i))])) + (0.1f * light[u32(((3i * (v101 - 1i)) + 2i))]))));  // City.java:1752
                  sqrt_6 = sqrt(tc_fmax(0.0f, tc_fmin(1.0f, ((0.3f * light[u32((3i * (v101 + 1i)))]) + (0.6f * light[u32(((3i * (v101 + 1i)) + 1i))])) + (0.1f * light[u32(((3i * (v101 + 1i)) + 2i))]))));  // City.java:1752
                  sqrt_7 = sqrt(tc_fmax(0.0f, tc_fmin(1.0f, ((0.3f * light[u32((3i * (v119 - 1i)))]) + (0.6f * light[u32(((3i * (v119 - 1i)) + 1i))])) + (0.1f * light[u32(((3i * (v119 - 1i)) + 2i))]))));  // City.java:1752
                  sqrt_8 = sqrt(tc_fmax(0.0f, tc_fmin(1.0f, ((0.3f * light[u32((3i * (v119 + 1i)))]) + (0.6f * light[u32(((3i * (v119 + 1i)) + 1i))])) + (0.1f * light[u32(((3i * (v119 + 1i)) + 2i))]))));  // City.java:1752
                  v392 = sqrt_1 + sqrt_2;  // City.java:1770
                  v393 = 2.0f * sqrt_;  // City.java:1770
                  if ((tc_isnan((((2.0f * abs(v392 - v393)) + abs((sqrt_6 + sqrt_8) - (2.0f * sqrt_4))) + abs((sqrt_5 + sqrt_7) - (2.0f * sqrt_3)))) || tc_isnan((((2.0f * abs((sqrt_3 + sqrt_4) - v393)) + abs((sqrt_5 + sqrt_6) - (2.0f * sqrt_1))) + abs((sqrt_7 + sqrt_8) - (2.0f * sqrt_2))))) || ((((2.0f * abs(v392 - v393)) + abs((sqrt_6 + sqrt_8) - (2.0f * sqrt_4))) + abs((sqrt_5 + sqrt_7) - (2.0f * sqrt_3))) < (((2.0f * abs((sqrt_3 + sqrt_4) - v393)) + abs((sqrt_5 + sqrt_6) - (2.0f * sqrt_1))) + abs((sqrt_7 + sqrt_8) - (2.0f * sqrt_2))))) {
                    flat = 0i;
                  } else {
                    flat = 1i;
                  }
                  v422 = flat == 0i;  // City.java:1771
                  if (v422) {
                    one = sqrt_3;
                  } else {
                    one = sqrt_1;
                  }
                  if (v422) {
                    two = sqrt_4;
                  } else {
                    two = sqrt_2;
                  }
                  abs_ = abs(one - sqrt_);  // City.java:1773
                  abs_1 = abs(two - sqrt_);  // City.java:1773
                  if ((tc_isnan(abs_) || tc_isnan(abs_1)) || (abs_ < abs_1)) {
                    first = 0i;
                  } else {
                    first = 1i;
                  }
                  if (v422) {
                    v428 = 1i;
                  } else {
                    v428 = wide;
                  }
                  v429 = first == 0i;  // City.java:1774
                  if (v429) {
                    v431 = 1i;
                  } else {
                    v431 = -1i;
                  }
                  across = v428 * v431;  // City.java:1774
                  if (v422) {
                    along = wide;
                  } else {
                    along = 1i;
                  }
                  if (v429) {
                    v433 = two;
                  } else {
                    v433 = one;
                  }
                  half_ = 0.5f * (sqrt_ + v433);  // City.java:1776
                  enough = 0.25f * tc_fmax(abs_, abs_1);  // City.java:1777
                  last = (v6 - wide) - 1i;  // City.java:1778
                  way = -1i;
                  all = 0.0f;
                  best = 99.0f;
                  ends = 0.0f;
                  loop {
                    if (way > 1i) {
                      break;
                    } else {
                      i = 1i;
                      end = 0.0f;
                      far = 0i;
                      loop {
                        if (i > 12i) {
                          break;
                        } else {
                          if ((tc_isnan(abs(end)) || tc_isnan(enough)) || (abs(end) >= enough)) {
                            break;
                          } else {
                            switch (0i) {
                            default: {
                              at = id + ((way * i) * along);  // City.java:1786
                              if (!(at <= wide)) {
                                if (!(at >= last)) {
                                  end_1 = (0.5f * (sqrt(tc_fmax(0.0f, tc_fmin(1.0f, ((0.3f * light[u32((3i * at))]) + (0.6f * light[u32(((3i * at) + 1i))])) + (0.1f * light[u32(((3i * at) + 2i))])))) + sqrt(tc_fmax(0.0f, tc_fmin(1.0f, ((0.3f * light[u32((3i * (at + across)))]) + (0.6f * light[u32(((3i * (at + across)) + 1i))])) + (0.1f * light[u32(((3i * (at + across)) + 2i))])))))) - half_;
                                  break;
                                }
                              }
                              end_1 = 1.0f;
                            }
                            }
                            i_1 = i + 1i;  // City.java:1785
                            end = end_1;
                            far = i;
                            i = i_1;
                          }
                        }
                      }
                      v485 = f32(far);  // City.java:1790
                      all_1 = all + v485;  // City.java:1790
                      if ((tc_isnan(v485) || tc_isnan(best)) || (v485 >= best)) {
                        best_1 = best;
                        ends_1 = ends;
                      } else {
                        best_1 = v485;
                        ends_1 = end;
                      }
                      way = way + 2i;  // City.java:1782
                      all = all_1;
                      best = best_1;
                      ends = ends_1;
                    }
                  }
                  if ((tc_isnan(ends) || tc_isnan(0.0f)) || (ends >= 0.0f)) {
                    v488 = 0i;
                  } else {
                    v488 = 1i;
                  }
                  if ((tc_isnan(sqrt_) || tc_isnan(half_)) || (sqrt_ >= half_)) {
                    v490 = 0i;
                  } else {
                    v490 = 1i;
                  }
                  if (v488 == v490) {
                    part = 0.0f;
                  } else {
                    part = 0.5f - (best / all);
                  }
                  max_ = tc_fmax(0.0f, tc_fmin(1.0f, abs(((((((2.0f * ((v392 + sqrt_3) + sqrt_4)) + sqrt_5) + sqrt_6) + sqrt_7) + sqrt_8) / 12.0f) - sqrt_) / range));  // City.java:43
                  soft = (max_ * max_) * (3.0f - (2.0f * max_));  // City.java:1798
                  part_1 = tc_fmax(part, (0.4f * soft) * soft);  // City.java:1799
                  if ((tc_isnan(part_1) || tc_isnan(0.01f)) || (part_1 <= 0.01f)) {
                    is = 0.0f;
                  } else {
                    if (v422) {
                      v517 = 0.0f;
                    } else {
                      v517 = 1.0f;
                    }
                    v518 = part_1 + v517;  // City.java:1800
                    if (v429) {
                      v520 = 1.0f;
                    } else {
                      v520 = -1.0f;
                    }
                    is = v518 * v520;
                  }
                  is_1 = is;
                }
                beside = is_1;
                break;
              }
            }
          }
        }
      }
      beside = 0.0f;
    }
    }
    abs_2 = abs(beside);  // City.java:1832
    v187 = (tc_isnan(abs_2) || tc_isnan(1.0f)) || (abs_2 < 1.0f);  // City.java:1832
    if (v187) {
      if ((tc_isnan(beside) || tc_isnan(0.0f)) || (beside <= 0.0f)) {
        v193 = -1i;
      } else {
        v193 = 1i;
      }
    } else {
      if ((tc_isnan(beside) || tc_isnan(0.0f)) || (beside <= 0.0f)) {
        v193 = 0i - wide;
      } else {
        v193 = wide;
      }
    }
    other = id + v193;  // City.java:1832
    if (v187) {
      beside_1 = abs_2;
    } else {
      beside_1 = abs_2 - 1.0f;
    }
    v200 = f32(x) - (f32(wide) * 0.5f);  // City.java:1834
    v212 = f32(y) - (f32(tall) * 0.5f);  // City.java:1834
    edge = 1.0f - (0.24f * tc_pow((((v200 * v200) / (f32(wide * wide) * 0.25f)) * 0.6f) + (((v212 * v212) / (f32(tall * tall) * 0.25f)) * 0.4f), 1.5f));  // City.java:1834
    v225 = 3i * id;  // City.java:1837
    v226 = (tc_isnan(beside_1) || tc_isnan(0.0f)) || (beside_1 <= 0.0f);  // City.java:1838
    v227 = 3i * other;  // City.java:1839
    v228 = y <= 0i;  // City.java:1840
    v231 = x >= (wide - 1i);  // City.java:1840
    v233 = y >= (tall - 1i);  // City.java:1840
    v234 = v225 - 3i;  // City.java:1841
    v235 = v225 + 3i;  // City.java:1841
    v237 = 3i * (id - wide);  // City.java:1841
    v239 = 3i * (id + wide);  // City.java:1841
    v240 = 1.0f - line;  // City.java:1844
    v241 = (tc_isnan(many) || tc_isnan(0.0f)) || (many <= 0.0f);  // City.java:1845
    v242 = many + 1.0f;  // City.java:1846
    k = 0i;
    loop {
      if (k >= 3i) {
        break;
      } else {
        v = tc_fmin(4.0f, light[u32((v225 + k))]);  // City.java:1837
        if (v226) {
          if (v10) {
            v_1 = v;
          } else {
            if (v228) {
              v_1 = v;
            } else {
              if (v231) {
                v_1 = v;
              } else {
                if (v233) {
                  v_1 = v;
                } else {
                  mean = 0.25f * (((light[u32((v234 + k))] + light[u32((v235 + k))]) + light[u32((v237 + k))]) + light[u32((v239 + k))]);  // City.java:1841
                  v_1 = tc_fmax(0.0f, v + tc_fmax((-0.12f) * v, tc_fmin(0.12f * v, 0.3f * (v - mean))));  // City.java:1842
                }
              }
            }
          }
        } else {
          v_1 = v + ((tc_fmin(4.0f, light[u32((v227 + k))]) - v) * beside_1);
        }
        v_2 = v_1 * v240;  // City.java:1844
        if (v241) {
          before = 0.0f;
        } else {
          before = sum[u32((v225 + k))];
        }
        v_3 = ((before * many) + v_2) / v242;  // City.java:1846
        sum[u32((v225 + k))] = v_3;  // City.java:1847
        k = k + 1i;  // City.java:1836
      }
    }
    v_4 = (1.22f * (sum[u32(v225)] * edge)) * view[100u];  // City.java:1806
    if ((tc_isnan(v_4) || tc_isnan(0.6f)) || (v_4 >= 0.6f)) {
      is_2 = 0.6f + (0.4f * (1.0f - exp((-(v_4 - 0.6f)) / 0.4f)));
    } else {
      is_2 = v_4;
    }
    sqrt_9 = sqrt(tc_fmax(0.0f, tc_fmin(1.0f, is_2)));  // City.java:1808
    v_5 = (1.22f * (sum[u32((v225 + 1i))] * edge)) * view[100u];  // City.java:1806
    if ((tc_isnan(v_5) || tc_isnan(0.6f)) || (v_5 >= 0.6f)) {
      is_3 = 0.6f + (0.4f * (1.0f - exp((-(v_5 - 0.6f)) / 0.4f)));
    } else {
      is_3 = v_5;
    }
    sqrt_10 = sqrt(tc_fmax(0.0f, tc_fmin(1.0f, is_3)));  // City.java:1808
    v_6 = (1.22f * (sum[u32((v225 + 2i))] * edge)) * view[100u];  // City.java:1806
    if ((tc_isnan(v_6) || tc_isnan(0.6f)) || (v_6 >= 0.6f)) {
      is_4 = 0.6f + (0.4f * (1.0f - exp((-(v_6 - 0.6f)) / 0.4f)));
    } else {
      is_4 = v_6;
    }
    sqrt_11 = sqrt(tc_fmax(0.0f, tc_fmin(1.0f, is_4)));  // City.java:1808
    gray = ((0.25f * sqrt_9) + (0.5f * sqrt_10)) + (0.25f * sqrt_11);  // City.java:1852
    most_1 = tc_fmax(sqrt_9, tc_fmax(sqrt_10, sqrt_11));  // City.java:1853
    full = (most_1 - tc_fmin(sqrt_9, tc_fmin(sqrt_10, sqrt_11))) / tc_fmax(0.02f, most_1);  // City.java:1854
    more = 1.0f + (0.65f * tc_fmax(-0.25f, 1.0f - (1.35f * full)));  // City.java:1855
    k_1 = 0i;
    color = -16777216i;
    loop {
      if (k_1 >= 3i) {
        break;
      } else {
        if (k_1 != 0i) {
          if (k_1 != 1i) {
            v297 = sqrt_11;
          } else {
            v297 = sqrt_10;
          }
        } else {
          v297 = sqrt_9;
        }
        max_1 = tc_fmax(0.0f, tc_fmin(1.0f, gray + ((v297 - gray) * more)));  // City.java:43
        color = color | (tc_f2i((255.0f * (max_1 + ((((max_1 * max_1) * (3.0f - (2.0f * max_1))) - max_1) * 0.22f))) + 0.5f) << (u32((8i * k_1)) & 31u));  // City.java:1859
        k_1 = k_1 + 1i;  // City.java:1856
      }
    }
    picture[u32(id)] = color;  // City.java:1861
  }
}
