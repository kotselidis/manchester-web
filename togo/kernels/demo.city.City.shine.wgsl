// 0b5a5fe741257473
override tc_local_x: u32 = 1u;
override tc_local_y: u32 = 1u;
override tc_local_z: u32 = 1u;

@group(0) @binding(0) var<uniform> tc_args: array<vec4<u32>, 3>;
@group(0) @binding(2) var<storage, read_write> view: array<f32>;
@group(0) @binding(3) var<storage, read_write> light: array<f32>;
@group(0) @binding(4) var<storage, read_write> depth: array<f32>;
@group(0) @binding(5) var<storage, read_write> matte: array<f32>;
@group(0) @binding(6) var<storage, read_write> glow: array<f32>;
@group(0) @binding(7) var<storage, read_write> soft: array<f32>;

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
fn City_shine(@builtin(global_invocation_id) tc_thread: vec3<u32>) {
  var id: i32;
  var all: i32;
  var wide: i32;
  var tall: i32;
  var faces: f32;
  var near: f32;
  var v138: i32;
  var v139: i32;
  var frame: i32;
  var v141: i32;
  var qx: f32;
  var v146: i32;
  var qy: f32;
  var ix: i32;
  var iy: i32;
  var v154: i32;
  var v161: f32;
  var v167: f32;
  var v171: f32;
  var v172: i32;
  var v173: i32;
  var i: i32;
  var r: f32;
  var g: f32;
  var b: f32;
  var sum: f32;
  var ax: i32;
  var ay: i32;
  var at: i32;
  var other: f32;
  var v46: i32;
  var turned: f32;
  var w: f32;
  var r_1: f32;
  var g_1: f32;
  var b_1: f32;
  var sum_1: f32;
  var r_2: f32;
  var sum_2: f32;
  var g_2: f32;
  var b_2: f32;
  id = i32(tc_thread[0] + tc_args[0][3]);  // City.java:1698
  all = tc_f2i(view[33u]);  // City.java:1699
  wide = all / 2i;  // City.java:1700
  tall = tc_f2i(view[34u]) / 2i;  // City.java:1701
  if (!(id >= (all * tc_f2i(view[34u])))) {
    faces = matte[u32(((4i * id) + 3i))];  // City.java:1703
    if (!((tc_isnan(faces) || tc_isnan(0.0f)) || (faces <= 0.0f))) {
      if (!((tc_isnan(depth[u32(id)]) || tc_isnan(0.0f)) || (depth[u32(id)] <= 0.0f))) {
        near = depth[u32(id)];  // City.java:1705
        if ((tc_f2i(view[98u]) & 1i) != 0i) {
          v138 = 2721600i;
        } else {
          v138 = 0i;
        }
        v139 = 1360800i + v138;  // City.java:1446
        frame = tc_f2i(view[98u]);  // City.java:1707
        v141 = id % all;  // City.java:1708
        qx = f32(v141 - (frame & 1i)) * 0.5f;  // City.java:1708
        v146 = id / all;  // City.java:1709
        qy = f32(v146 - ((frame >> 1u) & 1i)) * 0.5f;  // City.java:1709
        ix = tc_f2i(floor(qx));  // City.java:1710
        iy = tc_f2i(floor(qy));  // City.java:1711
        v154 = tc_f2i(faces);  // City.java:1436
        v161 = (f32((v154 >> 16u) & 255i) - 127.0f) / 127.0f;  // City.java:1436
        v167 = (f32((v154 >> 8u) & 255i) - 127.0f) / 127.0f;  // City.java:1436
        v171 = (f32(v154 & 255i) - 127.0f) / 127.0f;  // City.java:1436
        v172 = wide - 1i;  // City.java:1720
        v173 = tall - 1i;  // City.java:1721
        i = 0i;
        r = 0.0f;
        g = 0.0f;
        b = 0.0f;
        sum = 0.0f;
        loop {
          if (i >= 4i) {
            break;
          } else {
            ax = max(0i, min(v172, ix + (i & 1i)));  // City.java:1720
            ay = max(0i, min(v173, iy + (i >> 1u)));  // City.java:1721
            at = (ay * wide) + ax;  // City.java:1722
            other = glow[u32(((v139 + (6i * at)) + 5i))];  // City.java:1723
            if ((tc_isnan(other) || tc_isnan(0.0f)) || (other <= 0.0f)) {
              r_1 = r;
              g_1 = g;
              b_1 = b;
              sum_1 = sum;
            } else {
              v46 = tc_f2i(other);  // City.java:1436
              turned = tc_fmax(0.0f, ((((f32((v46 >> 16u) & 255i) - 127.0f) / 127.0f) * v161) + (((f32((v46 >> 8u) & 255i) - 127.0f) / 127.0f) * v167)) + (((f32(v46 & 255i) - 127.0f) / 127.0f) * v171));  // City.java:1725
              w = ((0.05f + ((1.0f - tc_fmax(0.0f, tc_fmin(1.0f, abs(qx - f32(ax))))) * (1.0f - tc_fmax(0.0f, tc_fmin(1.0f, abs(qy - f32(ay))))))) * exp((-20.0f) * abs((glow[u32(((v139 + (6i * at)) + 4i))] / near) - 1.0f))) * (0.002f + (((turned * turned) * turned) * turned));  // City.java:1726
              r_1 = r + (w * soft[u32((3i * at))]);  // City.java:1727
              g_1 = g + (w * soft[u32(((3i * at) + 1i))]);  // City.java:1728
              b_1 = b + (w * soft[u32(((3i * at) + 2i))]);  // City.java:1729
              sum_1 = sum + w;  // City.java:1730
            }
            i = i + 1i;  // City.java:1719
            r = r_1;
            g = g_1;
            b = b_1;
            sum = sum_1;
          }
        }
        if ((tc_isnan(sum) || tc_isnan(1.0e-7f)) || (sum > 1.0e-7f)) {
          r_2 = r;
          sum_2 = sum;
          g_2 = g;
          b_2 = b;
        } else {
          r_2 = 0.25f;
          sum_2 = 1.0f;
          g_2 = 0.27f;
          b_2 = 0.31f;
        }
        light[u32((3i * id))] = (light[u32((3i * id))] + ((matte[u32((4i * id))] * r_2) / sum_2));  // City.java:1739
        light[u32(((3i * id) + 1i))] = (light[u32(((3i * id) + 1i))] + ((matte[u32(((4i * id) + 1i))] * g_2) / sum_2));  // City.java:1740
        light[u32(((3i * id) + 2i))] = (light[u32(((3i * id) + 2i))] + ((matte[u32(((4i * id) + 2i))] * b_2) / sum_2));  // City.java:1741
      }
    }
  }
}
