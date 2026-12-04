solution1 :: () {
    scoped_timer();
    Map := read_all_file_lines("data/input03.txt");

    Res: int;
    for Line, Row: Map {
        for C, Col: Line {
            if C != "#" continue;

            for I: 1..min(Map.count - Row - 1, Line.count - Col - 1) {
                if I >= Line.count break;
                if Map[Row + I][Col] == "#" && Map[Row][Col + I] == "#" && Map[Row + I][Col + I] == "#" {
                    Res += 1;
                    // print("Found at: (%, %) (%, %)\n", Row, Col, Row + I, Col + I);
                }
            }
        }
    }

    print("Day 03 - Solution 1: %\n", Res);
}

solution2 :: () {
    scoped_timer();
    Map := read_all_file_lines("data/input03.txt");

    is_valid :: (Pos: ivec2, Map: []string) -> bool {
        if Pos.Y >= 0 && Pos.Y < Map.count && Pos.X >= 0 && Pos.X < Map[Pos.Y].count {
            return Map[Pos.Y][Pos.X] == "#";
        }
        return false;
    }

    Res: int;
    for Line, Row: Map {
        for C, Col: Line {
            if C != "#" continue;

            Pos := ivec2.{ Col, Row };

            for Y: 0 .. Map.count - Row - 1 {
                for X: 1 .. Line.count - Col - 1 {
                    if X == 0 && Y == 0 continue;

                    E0 := ivec2.{X, Y};
                    E1 := ivec2.{-Y, X};
                    P1 := Pos + E0;
                    P2 := Pos + E1;
                    P3 := Pos + E0 + E1;
                    if is_valid(P1, Map) && is_valid(P2, Map) && is_valid(P3, Map) {
                        Res += 1;
                        // print("Found at: (%) (%) (%) (%)\n", Pos, P1, P2, P3);
                    }
                }
            }
        }
   }

    print("Day 03 - Solution 2: %\n", Res);
}

