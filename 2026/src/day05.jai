// INPUT :: "[9] [*9] [/2] [1->9] [oct] [bksp]";
INPUT :: "[1->9] [0->7] [bksp] [*6] [*9] [9] [2] [oct] [/3]";

solution1 :: () {
    scoped_timer();

    Res: [..]int;
    array_add(*Res, 0);

    for 0..2 {
        for I: 0..Res.count - 1 {
            for B: BUTTONS {
                NV := button_exec(B, Res[I]);
                array_add_if_unique(*Res, NV);
            }
        }
    }

    Sum := 0;
    for V: Res { Sum += V; }

    print("Day 05 - Solution 1: %\n", Sum);

    // print("Rep: 119915: %\n", button_exec({.REP, 1, 9}, 119915));
    // print("Oct: 123: %\n", button_exec({.OCT, 0, 0}, 123));
    // print("Oct: 173: %\n", button_exec({.OCT, 0, 0}, 173));
}

solution2 :: () {
    scoped_timer();

    Visited: [10_000]bool;

    test :: (V: int, Visited: []bool) {
        for BUTTONS {
            NV := button_exec(it, V);
            if NV > 9999 continue;

            if !Visited[NV] {
                Visited[NV] = true;
                test(NV, Visited);
            }
        }
    }

    test(0, Visited);
    Sum := 0;
    for Visited {
        if it { Sum += it_index; }
    }

    print("Day 05 - Solution 2: %\n", Sum);
}

button :: struct {
    Kind : enum { NUM; MUL; DIV; REP; OCT; BKSP; }= .NUM;
    V0 := 0;
    V1 := 0;
}

button_exec :: (B: button, V: int) -> int {
    if B.Kind == {
        case .NUM;
            V = V * 10 + B.V0;
        case .MUL;
            PrevV := V;
            V *= B.V0;
            assert(V >= PrevV);
        case .DIV;
            V /= B.V0;
        case .OCT;
            Prev := V;
            V = 0;
            Mul := 1;
            while Prev > 0 {
                D := Prev % 8;
                Prev /= 8;
                V += D * Mul;
                Mul *= 10;
            }
        case .BKSP; {
            V /= 10;
        }
        case .REP; {
            Prev := V;
            V = 0;
            Mul := 1;

            if Prev == 0 && B.V0 == 0 {
                V = B.V1;
            }
            else {
                while Prev > 0 {
                    D := Prev % 10;
                    Prev /= 10;
                    D = ifx D == B.V0 then B.V1 else D;
                    V += Mul * D;
                    Mul *= 10;
                }
            }
        }
    }

    return V;
}

parse_button :: (S: string) -> button, string {
    R := S;
    B: button;
    while R.count > 0 && R[0] == " " advance(*R, 1);

    R = expect(R, #char"[");
    Ok: bool;

    if match(*R, #char "*") {
        B.Kind = .MUL;
        B.V0, R = parse_int(R);
    }
    else if match(*R, #char "/") {
        B.Kind = .DIV;
        B.V0, R = parse_int(R);
    }
    else if match(*R, "oct") {
        B.Kind = .OCT;
    }
    else if match(*R, "bksp") {
        B.Kind = .BKSP;
    }
    else {
        B.V0, R = parse_int(R);
        if match(*R, "->") {
            B.Kind = .REP;
            B.V1, R = parse_int(R);
        }
    }

    R = expect(R, #char "]");

    return B, R;
}

parse_input :: (In: string) -> []button {
    I := In;
    Res: [..]button;
    while I.count > 0 {
        B: button;
        B, I = parse_button(I);
        array_add(*Res, B);
    }
    return Res;
}

BUTTONS :: #run parse_input(INPUT);

