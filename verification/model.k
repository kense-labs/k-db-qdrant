import std;
import db_qdrant from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var col = db_qdrant::PointCollection { dim: 2, .. };
    db_qdrant::upsert_point(col, 1, 1, 1, 1); // dot(1,1)=2
    db_qdrant::upsert_point(col, 2, 2, 2, 2); // dot(1,1)=4
    var idx: i64 = 0;
    for qdim in 1..3 {
        for top_k in 0..3 {
            for ftag in 0..3 {
                for ms in 2..5 {
                    let exp = qdim == 2 && top_k > 0;
                    var h:   i64 = 0;
                    var bid: i64 = -1;
                    var bsc: i64 = 0;
                    if exp {
                        if (ftag == 0 || ftag == 1) && 2 >= ms { h += 1; bid = 1; bsc = 2; }
                        if (ftag == 0 || ftag == 2) && 4 >= ms { h += 1; bid = 2; bsc = 4; }
                    }
                    let ret = if h < top_k { h } else { top_k };
                    let r = db_qdrant::search_points(col, 5, qdim, 1, 1, ftag, ms, top_k);
                    let post = if exp {
                        r.rc == 0 && r.hits == ret && r.best_id == bid && r.best_score == bsc
                    } else {
                        r.rc > 0 && r.best_id == -1 && r.req_id == 5
                    };
                    law(idx, exp, r.ok, post);
                    idx += 1;
                }
            }
        }
    }
}
