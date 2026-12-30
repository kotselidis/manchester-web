// bdcc8126def785a5
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> view: array<f32>;
@group(0) @binding(3) var<storage, read_write> ground: array<f32>;
@group(0) @binding(4) var<storage, read_write> things: array<i32>;
@group(0) @binding(5) var<storage, read_write> shapes: array<i32>;
@group(0) @binding(6) var<storage, read_write> forms: array<f32>;
@group(0) @binding(7) var<storage, read_write> high: array<f32>;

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
fn City_build(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  var world: i32;
  var cell: i32;
  var t: i32;
  var v15: bool;
  var from_: i32;
  var thing: i32;
  var most: f32;
  var v28: f32;
  var max_: f32;
  var v54: f32;
  var most_1: f32;
  var layer: i32;
  var layer_1: i32;
  var most_2: f32;
  var v71: i32;
  var v123: i32;
  var what: i32;
  var v80: bool;
  var v125: bool;
  var r: i32;
  var max_1: f32;
  var v147: f32;
  var year: f32;
  var step_: f32;
  var came: f32;
  var v154: bool;
  var v224: f32;
  var max_2: f32;
  var v235: f32;
  var max_3: f32;
  var v246: f32;
  var max_4: f32;
  var is: f32;
  var is_1: f32;
  var v171: f32;
  var at: i32;
  var many: i32;
  var v86: i32;
  var v87: bool;
  var v88: bool;
  var v89: bool;
  var v90: bool;
  var v91: bool;
  var i: i32;
  var most_3: f32;
  var pair: i32;
  var shapes_val: i32;
  var r_1: i32;
  var max_5: f32;
  var v193: f32;
  var year_1: f32;
  var step_1: f32;
  var came_1: f32;
  var v313: f32;
  var max_6: f32;
  var v324: f32;
  var max_7: f32;
  var v334: f32;
  var max_8: f32;
  var is_2: f32;
  var is_3: f32;
  var v216: f32;
  var shapes_val_1: i32;
  var r_2: i32;
  var max_9: f32;
  var v286: f32;
  var year_2: f32;
  var step_2: f32;
  var came_2: f32;
  var v350: f32;
  var max_10: f32;
  var v361: f32;
  var max_11: f32;
  var v371: f32;
  var max_12: f32;
  var is_4: f32;
  var is_5: f32;
  var v308: f32;
  var most_4: f32;
  var jump: i32 = 0i;
  id = i32(tc_thread[0] + tc_args[0][3]);  // City.java:121
  world = id / 9000000i;  // City.java:122
  if (!(id >= 27000000i)) {
    if (!(((tc_f2i(view[38u]) >> (u32(world) & 31u)) & 1i) != 1i)) {
      cell = id % 9000000i;  // City.java:124
      if (world != 1i) {
        t = 40i;
      } else {
        t = 60i;
      }
      v15 = world != 2i;  // City.java:126
      if (v15) {
        from_ = cell;
      } else {
        from_ = 9000000i + cell;
      }
      thing = things[u32(from_)];  // City.java:127
      most = ground[u32(from_)];  // City.java:128
      if (((thing >> 26u) & 1i) != 0i) {
        most_1 = most;
      } else {
        v28 = 0.25f * f32(thing & 1023i);  // City.java:130
        if (v15) {
          max_ = tc_fmax(0.0f, tc_fmin(1.0f, (view[u32((t + 6i))] - (f32((thing >> 10u) & 255i) * 10.5f)) / 90.0f));  // City.java:43
          v54 = (max_ * max_) * (3.0f - (2.0f * max_));
        } else {
          v54 = 1.0f;
        }
        most_1 = most + (v28 * v54);  // City.java:130
      }
      if (v15) {
        layer = 0i;
      } else {
        layer = 8i;
      }
      layer_1 = layer;
      most_2 = most_1;
      loop {
        if (v15) {
          v71 = 8i;
        } else {
          v71 = 9i;
        }
        if (layer_1 >= v71) {
          high[u32(id)] = (most_2 + 0.1f);  // City.java:147
          break;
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
                        if (!((tc_isnan(view[u32(((t + layer_1) - 3i))]) || tc_isnan(0.0f)) || (view[u32(((t + layer_1) - 3i))] <= 0.0f))) {
                          break;
                        }
                      } else {
                        if (!((tc_isnan(view[u32((t + 7i))]) || tc_isnan(0.0f)) || (view[u32((t + 7i))] <= 0.0f))) {
                          break;
                        }
                      }
                    } else {
                      if (!((tc_isnan(view[u32((t + 6i))]) || tc_isnan(0.0f)) || (view[u32((t + 6i))] <= 0.0f))) {
                        break;
                      }
                    }
                    v123 = 0i;
                    jump = 1i; break;
                  }
                }
                }
                if (jump == 1i) {
                  jump = 0i;
                  break;
                }
                v123 = 1i;
              }
              }
              if (v123 == 0i) {
                most_4 = most_2;
                break;
              }
            }
            what = shapes[u32(((4i + (layer_1 * 9000000i)) + cell))];  // City.java:134
            v80 = what <= 0i;  // City.java:135
            if (v80) {
              if (what >= 0i) {
                most_4 = most_2;
              } else {
                at = (shapes[0u] - what) - 1i;  // City.java:138
                many = shapes[u32((at + 1i))];  // City.java:139
                v86 = at + 2i;  // City.java:141
                v87 = layer_1 != 8i;  // City.java:115
                v88 = layer_1 != 0i;  // City.java:97
                v89 = layer_1 != 1i;  // City.java:101
                v90 = layer_1 != 2i;  // City.java:103
                v91 = layer_1 <= 2i;  // City.java:107
                i = 0i;
                most_3 = most_2;
                loop {
                  if (i >= many) {
                    most_4 = most_3;
                    break;
                  } else {
                    pair = shapes[1u] + (2i * shapes[u32((v86 + i))]);  // City.java:141
                    shapes_val = shapes[u32(pair)];  // City.java:142
                    if (shapes_val <= 0i) {
                      is_3 = 0.0f;
                    } else {
                      if (v87) {
                        switch (0i) {
                        default: {
                          r_1 = shapes_val * 17i;  // City.java:91
                          max_5 = tc_fmax(0.0f, tc_fmin(1.0f, (view[u32((t + 6i))] - (forms[u32((r_1 + 13i))] * 10.5f)) / 90.0f));  // City.java:43
                          v193 = (max_5 * max_5) * (3.0f - (2.0f * max_5));  // City.java:52
                          year_1 = view[u32((t + 5i))];  // City.java:93
                          step_1 = forms[u32((r_1 + 14i))];  // City.java:94
                          came_1 = forms[u32((r_1 + 15i))];  // City.java:95
                          if (!v88) {
                            if (!((tc_isnan(step_1) || tc_isnan(0.0f)) || (step_1 <= 0.0f))) {
                              v313 = step_1 - tc_fmin(4.0f, step_1);  // City.java:98
                              max_6 = tc_fmax(0.0f, tc_fmin(1.0f, (year_1 - v313) / (step_1 - v313)));  // City.java:43
                              is_2 = (max_6 * max_6) * (3.0f - (2.0f * max_6));
                              break;
                            }
                          }
                          if (!v88) {
                            if (!((tc_isnan(came_1) || tc_isnan(0.0f)) || (came_1 <= 0.0f))) {
                              v324 = came_1 - 1.0f;  // City.java:100
                              max_7 = tc_fmax(0.0f, tc_fmin(1.0f, (year_1 - v324) / (came_1 - v324)));  // City.java:43
                              is_2 = v193 * ((max_7 * max_7) * (3.0f - (2.0f * max_7)));  // City.java:100
                              break;
                            }
                          }
                          if (v89) {
                            if (v90) {
                              if (v87) {
                                if (v91) {
                                  is_2 = v193;
                                } else {
                                  is_2 = view[u32(((t + layer_1) - 3i))] * (1.0f - v193);  // City.java:108
                                }
                              } else {
                                is_2 = view[u32((t + 8i))];  // City.java:106
                              }
                            } else {
                              is_2 = view[u32((t + 7i))];  // City.java:104
                            }
                          } else {
                            v334 = came_1 - 1.0f;  // City.java:102
                            max_8 = tc_fmax(0.0f, tc_fmin(1.0f, (year_1 - v334) / (came_1 - v334)));  // City.java:43
                            is_2 = v193 * (1.0f - ((max_8 * max_8) * (3.0f - (2.0f * max_8))));  // City.java:102
                          }
                        }
                        }
                        is_3 = is_2;
                      } else {
                        is_3 = 1.0f;
                      }
                    }
                    if ((tc_isnan(is_3) || tc_isnan(0.002f)) || (is_3 <= 0.002f)) {
                      v216 = 0.0f;
                    } else {
                      v216 = forms[u32(((shapes_val * 17i) + 12i))] + (is_3 * forms[u32(((shapes_val * 17i) + 11i))]);
                    }
                    shapes_val_1 = shapes[u32((pair + 1i))];  // City.java:142
                    if (shapes_val_1 <= 0i) {
                      is_5 = 0.0f;
                    } else {
                      if (v87) {
                        switch (0i) {
                        default: {
                          r_2 = shapes_val_1 * 17i;  // City.java:91
                          max_9 = tc_fmax(0.0f, tc_fmin(1.0f, (view[u32((t + 6i))] - (forms[u32((r_2 + 13i))] * 10.5f)) / 90.0f));  // City.java:43
                          v286 = (max_9 * max_9) * (3.0f - (2.0f * max_9));  // City.java:52
                          year_2 = view[u32((t + 5i))];  // City.java:93
                          step_2 = forms[u32((r_2 + 14i))];  // City.java:94
                          came_2 = forms[u32((r_2 + 15i))];  // City.java:95
                          if (!v88) {
                            if (!((tc_isnan(step_2) || tc_isnan(0.0f)) || (step_2 <= 0.0f))) {
                              v350 = step_2 - tc_fmin(4.0f, step_2);  // City.java:98
                              max_10 = tc_fmax(0.0f, tc_fmin(1.0f, (year_2 - v350) / (step_2 - v350)));  // City.java:43
                              is_4 = (max_10 * max_10) * (3.0f - (2.0f * max_10));
                              break;
                            }
                          }
                          if (!v88) {
                            if (!((tc_isnan(came_2) || tc_isnan(0.0f)) || (came_2 <= 0.0f))) {
                              v361 = came_2 - 1.0f;  // City.java:100
                              max_11 = tc_fmax(0.0f, tc_fmin(1.0f, (year_2 - v361) / (came_2 - v361)));  // City.java:43
                              is_4 = v286 * ((max_11 * max_11) * (3.0f - (2.0f * max_11)));  // City.java:100
                              break;
                            }
                          }
                          if (v89) {
                            if (v90) {
                              if (v87) {
                                if (v91) {
                                  is_4 = v286;
                                } else {
                                  is_4 = view[u32(((t + layer_1) - 3i))] * (1.0f - v286);  // City.java:108
                                }
                              } else {
                                is_4 = view[u32((t + 8i))];  // City.java:106
                              }
                            } else {
                              is_4 = view[u32((t + 7i))];  // City.java:104
                            }
                          } else {
                            v371 = came_2 - 1.0f;  // City.java:102
                            max_12 = tc_fmax(0.0f, tc_fmin(1.0f, (year_2 - v371) / (came_2 - v371)));  // City.java:43
                            is_4 = v286 * (1.0f - ((max_12 * max_12) * (3.0f - (2.0f * max_12))));  // City.java:102
                          }
                        }
                        }
                        is_5 = is_4;
                      } else {
                        is_5 = 1.0f;
                      }
                    }
                    if ((tc_isnan(is_5) || tc_isnan(0.002f)) || (is_5 <= 0.002f)) {
                      v308 = 0.0f;
                    } else {
                      v308 = forms[u32(((shapes_val_1 * 17i) + 12i))] + (is_5 * forms[u32(((shapes_val_1 * 17i) + 11i))]);
                    }
                    most_3 = tc_fmax(most_3, tc_fmax(v216, v308));  // City.java:142
                    i = i + 1i;  // City.java:140
                  }
                }
              }
            } else {
              if (v80) {
                is_1 = 0.0f;
              } else {
                v125 = layer_1 != 8i;  // City.java:115
                if (v125) {
                  switch (0i) {
                  default: {
                    r = what * 17i;  // City.java:91
                    max_1 = tc_fmax(0.0f, tc_fmin(1.0f, (view[u32((t + 6i))] - (forms[u32((r + 13i))] * 10.5f)) / 90.0f));  // City.java:43
                    v147 = (max_1 * max_1) * (3.0f - (2.0f * max_1));  // City.java:52
                    year = view[u32((t + 5i))];  // City.java:93
                    step_ = forms[u32((r + 14i))];  // City.java:94
                    came = forms[u32((r + 15i))];  // City.java:95
                    v154 = layer_1 != 0i;  // City.java:97
                    if (!v154) {
                      if (!((tc_isnan(step_) || tc_isnan(0.0f)) || (step_ <= 0.0f))) {
                        v224 = step_ - tc_fmin(4.0f, step_);  // City.java:98
                        max_2 = tc_fmax(0.0f, tc_fmin(1.0f, (year - v224) / (step_ - v224)));  // City.java:43
                        is = (max_2 * max_2) * (3.0f - (2.0f * max_2));
                        break;
                      }
                    }
                    if (!v154) {
                      if (!((tc_isnan(came) || tc_isnan(0.0f)) || (came <= 0.0f))) {
                        v235 = came - 1.0f;  // City.java:100
                        max_3 = tc_fmax(0.0f, tc_fmin(1.0f, (year - v235) / (came - v235)));  // City.java:43
                        is = v147 * ((max_3 * max_3) * (3.0f - (2.0f * max_3)));  // City.java:100
                        break;
                      }
                    }
                    if (layer_1 != 1i) {
                      if (layer_1 != 2i) {
                        if (v125) {
                          if (layer_1 <= 2i) {
                            is = v147;
                          } else {
                            is = view[u32(((t + layer_1) - 3i))] * (1.0f - v147);  // City.java:108
                          }
                        } else {
                          is = view[u32((t + 8i))];  // City.java:106
                        }
                      } else {
                        is = view[u32((t + 7i))];  // City.java:104
                      }
                    } else {
                      v246 = came - 1.0f;  // City.java:102
                      max_4 = tc_fmax(0.0f, tc_fmin(1.0f, (year - v246) / (came - v246)));  // City.java:43
                      is = v147 * (1.0f - ((max_4 * max_4) * (3.0f - (2.0f * max_4))));  // City.java:102
                    }
                  }
                  }
                  is_1 = is;
                } else {
                  is_1 = 1.0f;
                }
              }
              if ((tc_isnan(is_1) || tc_isnan(0.002f)) || (is_1 <= 0.002f)) {
                v171 = 0.0f;
              } else {
                v171 = forms[u32(((what * 17i) + 12i))] + (is_1 * forms[u32(((what * 17i) + 11i))]);
              }
              most_4 = tc_fmax(most_2, v171);  // City.java:136
            }
          }
          }
          layer_1 = layer_1 + 1i;  // City.java:132
          most_2 = most_4;
        }
      }
    }
  }
}
