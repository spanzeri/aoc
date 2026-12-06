WAYPOINTS :: "roygbv";

get_index :: (C: u8) -> int {
    if C == {
        case  "r";  return 0;
        case  "o";  return 1;
        case  "y";  return 2;
        case  "g";  return 3;
        case  "b";  return 4;
        case  "v";  return 5;
    }
    return 0;
}

get_distance :: (C: u8, N: u8) -> int {
    CIx := get_index(C);
    NIx := get_index(N);
    if NIx <= CIx { NIx += 6; }
    return NIx - CIx;
}

precompute :: () {
}

solution1 :: () {
    Program := read_one_line_file("data/input02.txt");

    Pos :u8= #char"r";
    Res := 0;
    for Program {
        Res += get_distance(Pos, it);
        Pos = it;
    }
    
    print("Day 02 - Solution 1: %\n", Res);
}

solution2 :: () {
    Program := read_one_line_file("data/input02.txt");

    find_best_distance :: (Pos: u8, Program: string) -> u8, string, int {
        BD: int;
        BIdx := 0;
        for Program {
            D := get_distance(Pos, it);
            if D == 6 {
                BIdx = it_index;
                BD = 6;
                break;
            }
            else if D > BD {
                BIdx = it_index;
                BD = D;
            }
        }
        Program[0], Program[BIdx] = Program[BIdx], Program[0];
        return Program[0], slice(Program, 1, Program.count), BD;
    }

    Pos :u8= #char"r";
    Res: int;
    while Program.count > 0 {
        Dist: int;
        Pos, Program, Dist = find_best_distance(Pos, Program);
        Res += Dist;
    }

    print("Day 02 - Solution 2: %\n", Res);
}

