namespace db_qdrant;

import std;
import .internal.db_qdrant_core;

struct PointCollection {
    dim:   i64     = 2,
    count: i64     = 0,
    ids:   i64[16] = [0; 16],
    tag:   i64[16] = [0; 16],
    vx:    i64[16] = [0; 16],
    vy:    i64[16] = [0; 16],
}

struct VectorHit {
    ok:         bool = false,
    rc:         i64  = 0,
    req_id:     i64  = 0,
    hits:       i64  = 0,
    best_id:    i64  = -1,
    best_score: i64  = 0,
}

inline fn qdrant_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    return "vector dimension mismatch or invalid top_k";
}

inline fn upsert_point(c: PointCollection&, id: i64, tag: i64, x: i64, y: i64) -> bool {
    if c.count >= 16 || id <= 0 { return false; }
    let i = c.count;
    c.ids[(i) & 15] = id;
    c.tag[(i) & 15] = tag;
    c.vx[(i) & 15] = x;
    c.vy[(i) & 15] = y;
    c.count = i + 1;
    return true;
}

inline fn search_points(c: PointCollection&, req_id: i64, qdim: i64, qx: i64, qy: i64, filter_tag: i64, min_score: i64, top_k: i64) -> VectorHit {
    if req_id <= 0 || qdim != c.dim || top_k <= 0 {
        return VectorHit { ok: false, rc: 1, req_id: req_id, best_id: -1, .. };
    }
    var hits:       i64 = 0;
    var best_id:    i64 = -1;
    var best_score: i64 = -999999;
    for i in 0..c.count {
        if filter_tag > 0 && c.tag[(i) & 15] != filter_tag { continue; }
        let dot = db_qdrant_core::dot2(qx, qy, c.vx[(i) & 15], c.vy[(i) & 15]);
        if dot >= min_score {
            hits += 1;
            if dot > best_score {
                best_score = dot;
                best_id = c.ids[(i) & 15];
            }
        }
    }
    let ret = if hits < top_k { hits } else { top_k };
    return VectorHit {
        ok:         true,
        rc:         0,
        req_id:     req_id,
        hits:       ret,
        best_id:    best_id,
        best_score: if hits > 0 { best_score } else { 0 },
    };
}
