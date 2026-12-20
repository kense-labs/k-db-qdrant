import std;
import db_qdrant from "..";

fn main() {
    var col = db_qdrant::PointCollection { dim: 2, .. };
    assert(db_qdrant::upsert_point(col, 1, 1, 2, 1));
    assert(db_qdrant::upsert_point(col, 2, 1, 4, 3));
    assert(db_qdrant::upsert_point(col, 3, 2, 9, 9));

    let r = db_qdrant::search_points(col, 10, 2, 1, 1, 1, 3, 5);
    assert(r.ok && r.hits == 2 && r.best_id == 2 && r.best_score == 7);

    let bad = db_qdrant::search_points(col, 11, 3, 1, 1, 0, 0, 5);
    assert(!bad.ok && bad.rc == 1 && bad.req_id == 11);
    assert(db_qdrant::qdrant_diagnostic(bad.rc) == "vector dimension mismatch or invalid top_k");
    print("E2E OK");
}
