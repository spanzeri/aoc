Map: []string;
Rows, Cols: int;

precompute :: () {
    Map = read_all_file_lines("data/input09.txt");
    Rows = Map.count;
    Cols = Map[0].count;
}

solution1 :: () {
    deduce_trace_shapes();
    print("Day 09 - Solution 1: %\n", compute_print_time());
}

solution2 :: () {
    solve_board();
    // print_map();
    print("Day 09 - Solution 2: %\n", compute_print_time());
}

deduce_trace_shapes :: () -> int {
    Count := 0;
    while true {
        LoopCount := 0;

        for R: 0..Rows - 1 {
            for C: 0..Cols - 1 {
                Start := ivec2.{C, R};
                if Map[R][C] != "." { continue; }

                P: u8;
                ValidCount := 0;
                for PP: "|-F7LJ" {
                    if is_valid(Start, PP) {
                        P = PP;
                        ValidCount += 1;
                    }
                }

                if ValidCount == 1 {
                    LoopCount += 1;
                    Map[R][C] = P;
                }
            }
        }

        if LoopCount == 0 {
            break;
        }
        Count += LoopCount;
    }
    return Count;
}

deduce_one :: (P: ivec2) -> bool {
    assert(get_pos(P) == ".");
    Count: int;
    Shape: u8;
    for S: "|-F7LJ" {
        if is_valid(P, S) {
            Count += 1;
            Shape = S;
        }
    }

    if Count == 1 {
        Map[P.Y][P.X] = Shape;
        return true;
    }
    return false;
}

color :: struct {
    S: ivec2;
    E: ivec2;
};

compare :: inline (A: color, B: color) -> bool { return A.S == B.S && A.E == B.E; }

SHAPES :: "|-F7LJ";

solve_board :: () {
    Ok := solve_internal();
    assert(Ok);
}

compute_loop_size :: (P: ivec2) -> int {
    C0, C1 := get_connections(P);
    Curr := C1;
    Prev := P;
    Count := 0;
    while true {
        if get_pos(Curr) == "." { return 0; }
        Count += 1;
        if Curr == P { return Count; }

        C0, C1 = get_connections(Curr);
        if C0 == Prev { Curr, Prev = C1, Curr; }
        else { Curr, Prev = C0, Curr; }
    }
    assert(false);
    return 0;
}

has_valid :: (P: ivec2) -> bool {
    C := get_pos(P);
    if C == "#" { return true; }
    if C != "." { return is_valid(P, C); }

    for S: SHAPES {
        if is_valid(P, S) { return true; }
    }
    return false;
}


solve_internal :: () -> bool {
    MapCopy := NewArray(140, [140]u8);
    defer array_free(MapCopy);

    // MapCopy: [140][140]u8;

    Traces := 0;
    Free := 0;

    for R: 0..Rows - 1 {
        for C: 0..Cols - 1 {
            MapCopy[R][C] = Map[R][C];
            P := ivec2.{C, R};

            if !has_valid(P) {
                return false;
            }

            if is_trace({C, R})        { Traces += 1; }
            if get_pos( {C, R}) == "." { Free += 1; }
        }
    }

    // print("Number of free places: %\n", Free);
    // print_map();

    Success := false;
    defer {
        if !Success {
            for R: 0..Rows - 1 {
                for C: 0..Cols - 1 {
                    Map[R][C] = MapCopy[R][C];
                }
            }
        }
    }

    for R: 0..Rows - 1 {
        for C: 0..Cols - 1 {
            P := ivec2.{C, R};
            if get_pos(P) != "." { continue; }
            if !deduce_one(P) { continue; }

            Traces += 1;
            LoopSize := compute_loop_size(P);
            if LoopSize > 0 {
                Success = (LoopSize == Traces);
                return Success;
            }
        }
    }

    for R: 0..Rows - 1 {
        for C: 0..Cols - 1 {
            P := ivec2.{C, R};
            if get_pos(P) != "." { continue; }

            Count := 0;
            for S: SHAPES {
                if is_valid(P, S) {
                    Count += 1;
                    Map[R][C] = S;

                    if solve_internal() {
                        Success = true;
                        return Success;
                    }
                }
            }

            Map[R][C] = ".";
            return Success;
        }
    }

    return Success;
}
 
is_trace :: (P: ivec2) -> bool {
    T := get_pos(P);
    return T != "." && T != "#";
}

get_connections :: (P: ivec2) -> ivec2, ivec2 {
    if get_pos(P) == {
        case "-"; return P - {1, 0}, P + {1, 0};
        case "|"; return P - {0, 1}, P + {0, 1};
        case "F"; return P + {1, 0}, P + {0, 1};
        case "7"; return P - {1, 0}, P + {0, 1};
        case "L"; return P + {1, 0}, P - {0, 1};
        case "J"; return P - {1, 0}, P - {0, 1};
    }
    print("Found '%' at position (%, %)\n", get_pos(P), P.X, P.Y);
    assert(false);
    return {}, {};
}

is_valid :: (Pos: ivec2, P: u8) -> bool {
    PA := get_pos(Pos - {0, 1});
    PB := get_pos(Pos + {0, 1});
    PL := get_pos(Pos - {1, 0});
    PR := get_pos(Pos + {1, 0});
    CCA := can_connect(Pos, Pos - {0, 1});
    CCB := can_connect(Pos, Pos + {0, 1});
    CCL := can_connect(Pos, Pos - {1, 0});
    CCR := can_connect(Pos, Pos + {1, 0});

    MCA := PA == "7" || PA == "|" || PA == "F";
    MCB := PB == "J" || PB == "|" || PB == "L";
    MCL := PL == "F" || PL == "-" || PL == "L";
    MCR := PR == "7" || PR == "-" || PR == "J";

    if P == {
        case "-"; return CCL && CCR && !MCA && !MCB;
        case "|"; return CCA && CCB && !MCL && !MCR;
        case "F"; return CCB && CCR && !MCA && !MCL;
        case "7"; return CCL && CCB && !MCA && !MCR;
        case "L"; return CCA && CCR && !MCL && !MCB;
        case "J"; return CCA && CCL && !MCR && !MCB;
    }

    assert(false);
    return false;
}

get_pos :: (Pos: ivec2) -> u8 {
    if Pos.X < 0 || Pos.X >= Cols { return "#"; }
    if Pos.Y < 0 || Pos.Y >= Rows { return "#"; }
    return Map[Pos.Y][Pos.X];
}

can_connect :: (Start: ivec2, End: ivec2) -> bool {
    EndC := get_pos(End);

    if EndC == "." { return true; }
    if EndC == "#" { return false; }

    if Start.X < End.X { return EndC == "-" || EndC == "7" || EndC == "J"; }
    if Start.X > End.X { return EndC == "-" || EndC == "F" || EndC == "L"; }
    if Start.Y < End.Y { return EndC == "|" || EndC == "L" || EndC == "J"; }
    if Start.Y > End.Y { return EndC == "|" || EndC == "F" || EndC == "7"; }

    assert(false);
    return false;
}

compute_print_time :: () -> int {
    Time := 0;
    for Row, RowI: Map {
        for C, ColI: Row {
            Factor := 1 + RowI + ColI * 1000;
            if C == {
                case "|"; Time += 2 * Factor;
                case "-"; Time += 3 * Factor;
                case "F"; Time += 5 * Factor;
                case "7"; Time += 7 * Factor;
                case "L"; Time += 11 * Factor;
                case "J"; Time += 13 * Factor;
            }
        }
    }
    return Time;
}

print_map :: () {
    print("Map:\n");
    for R: Map {
        print("%\n", R);
    }
}
