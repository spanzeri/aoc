Regions: [..][]string;

precompute :: () {
    Lines := read_all_file_lines("data/input10.txt");
    Start := 0;
    for Lines {
        if it.count == 0 {
            array_add(*Regions, array_view(Lines, Start, it_index - Start));
            Start = it_index + 1;
        }
    }
    array_add(*Regions, array_view(Lines, Start, Lines.count - Start));

    // for R, RI: Regions {
    //     print("Region (%)\n", RI);
    //     for R: R {
    //         print("%\n", R);
    //     }
    // }
}

solution1 :: () {
    Res := 1;
    for Reg: Regions {
        Res *= solve_region1(Reg);
    }
    print("Day 10 - Solution 1: %\n", Res);
}

solution2 :: () {
    Res := 1;
    for Reg, RegI: Regions {
        RegRes := solve_region2(Reg);
        // print("Solved region % in: % instructions\n", RegI, RegRes);
        Res *= RegRes;
    }
    print("Day 10 - Solution 2: %\n", Res);
}

visited_map :: Table(int, void);

make_index :: (P: ivec2) -> int { return P.X + P.Y * 1000; }

was_visited :: (V: visited_map, K: ivec2) -> bool {
    return table_find_pointer(*V, make_index(K)) != null;
}

set_visited :: (V: *visited_map, K: ivec2) {
    find_or_add(V, make_index(K));
}

solve_region1 :: (Reg: []string) -> int {
    Robots: [..]ivec2;
    NumMoves := 0;

    for R, RR: Reg {
        for P, CC: R {
            if P == "@" {
                array_add(*Robots, {CC, RR});
            }
        }
    }

    step :: struct {
        P: ivec2;
        M: int;
    };

    P0s: [..]step;
    P1s: [..]step;


    for P: Robots {
        Visited: visited_map;
        array_reset(*P0s);
        array_reset(*P1s);

        array_add(*P0s, {P, 0});
        while true {
            assert(P0s.count > 0);

            for Start: P0s {
                // print("Testing position: (%, %) - Moves: %\n", Start.P.X, Start.P.Y, Start.M);
                Nbs := ivec2.[
                    Start.P + ivec2.{ 0, -1},
                    Start.P + ivec2.{-1,  0},
                    Start.P + ivec2.{ 1,  0},
                    Start.P + ivec2.{ 0,  1},
                ];

                for NP: Nbs {
                    if Reg[NP.Y][NP.X] == "S" {
                        // print("Robot to shelter in % moves\n", Start.M + 1);
                        NumMoves += Start.M + 1;
                        continue P;
                    }

                    if Reg[NP.Y][NP.X] == "#" continue;
                    if was_visited(Visited, NP) continue;

                    set_visited(*Visited, NP);
                    array_add(*P1s, {NP, Start.M + 1});
                }
            }

            P0s, P1s = P1s, P0s;
            array_reset(*P1s);
        }
    }

    // print("Found % moves\n", NumMoves);
    return NumMoves;
}

solve_region2 :: (Reg: []string) -> int {
    step :: struct {
        Robots: [12]ivec2;
        MoveCount: int;
    }

    Steps: [..]step;

    visited :: Table([12]int, void, given_compare_function = (K0: [12]int, K1: [12]int) -> bool {
        for I: 0..11 {
            if K0[I] != K1[I] return false;
        }
        return true;
    });
    was_visited :: (V: *visited, Key: []ivec2) -> bool {
        KK: [12]int;
        for K, KI: Key {
            KK[KI] = make_index(K);
        }
        return table_contains(V, KK);
    }

    set_visited :: (V: *visited, Key: []ivec2) {
        KK: [12]int;
        for K, KI: Key {
            KK[KI] = make_index(K);
        }
        find_or_add(V, KK);
    }

    print_step :: (Step: step, RobotCount: int, Reg: []string) {
        for R, RI: Reg {
            for C, CI: R {
                P := ivec2.{CI, RI};
                for RI: 0..RobotCount - 1 {
                    if Step.Robots[RI] == P {
                        print("@");
                        continue C;
                    }
                }

                if C == "#"      print("#");
                else if C == "S" print("S");
                else             print(".");
            }
            print("\n");
        }
    }

    Visited: visited;

    // Find initial state
    RobotCount := 0;
    Start: step;
    for C, CC: Reg[1] {
        if C == "@" {
            Start.Robots[RobotCount] = {CC, 1};
            RobotCount += 1;
        }
    }

    array_add(*Steps, Start);

    NextSteps: [..]step;

    while true {
        for S: Steps {
            // print("Number of steps left: % - Moves: %\n", Steps.count, S.MoveCount + 1);

            for Move: ivec2.[{0, 1}, {1, 0}, {0, -1}, {-1, 0}] {
                AnyMoved := false;
                InShelter := 0;

                NS := S;
                NS.MoveCount += 1;

                for RI: 0..RobotCount - 1 {
                    NP := NS.Robots[RI] + Move;

                    if Reg[NP.Y][NP.X] != "#" {
                        NS.Robots[RI] = NP;
                        AnyMoved = true;
                    }
                    else {
                        NP = NS.Robots[RI];
                    }

                    if Reg[NP.Y][NP.X] == "S" { InShelter += 1; }
                }

                // print("Found % in shelter after % moves\n", InShelter, NS.MoveCount);

                if InShelter == RobotCount {
                    return NS.MoveCount;
                }

                if !AnyMoved {
                    continue;
                }

                if was_visited(*Visited, NS.Robots) {
                    continue;
                }

                set_visited(*Visited, NS.Robots);

                // print("Step after % instructions\n", NS.MoveCount);
                // print_step(NS, RobotCount, Reg);

                array_add(*NextSteps, NS);
            }
        }

        if NextSteps.count == 0 break;
        Steps, NextSteps = NextSteps, Steps;

        array_reset(*NextSteps);
    }

    assert(false);
    return 0;
}

