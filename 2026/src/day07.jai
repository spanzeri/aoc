
precompute :: () {
    Lines := read_all_file_lines("data/input07.txt");

    for Lines {
        array_add(*Instructions, parse_instruction(it));
    }
}

solution1 :: () {
    // DebugPrint = true;
    Coords := solve_instruction("SHOVEL");
    print("Day 07 - Solution 1: %,%\n", Coords.X, Coords.Y);
}

solution2 :: () {
    // T := new_matrix(3, 4);
    // T[0][0] = make_fraction( 1); T[0][1] = make_fraction(-3); T[0][2] = make_fraction( 4); T[0][3] = make_fraction( 3);
    // T[1][0] = make_fraction( 2); T[1][1] = make_fraction(-5); T[1][2] = make_fraction( 6); T[1][3] = make_fraction( 6);
    // T[2][0] = make_fraction(-3); T[2][1] = make_fraction( 3); T[2][2] = make_fraction( 4); T[2][3] = make_fraction( 6);
    // gauss(T);
    // backsubstitution(T);

    Coords := solve_system("X");
    // Coords := solve_system("SHOVEL");
    assert(Coords[0].Num % Coords[0].Den == 0);
    assert(Coords[1].Num % Coords[1].Den == 0);
    print("Day 07 - Solution 2: %,%\n", Coords[0].Num / Coords[0].Den, Coords[1].Num / Coords[1].Den);
}

print_matrix :: (M: [][]fraction) {
    for R: M {
        print("|");
        for E: R {
            print(" (%/%) ", E.Num, E.Den);
        }
        print("|\n");
    }
}

Solutions: Table(string, ivec2);
Instructions: [..]instruction;
InFlight: Table(string, bool);
TheVoid: void;

instruction :: struct {
    Kind: enum { LOCATION; OFFSET; BETWEEN; };
    Name: string;
    Var: [2]string;
    Coords: ivec2;
    InFlight: bool;
}

solve_instruction :: (Name: string) -> ivec2 {
    for I: Instructions {
        if I.Name == Name {
            if I.Kind == {
                case .LOCATION;
                    return I.Coords;

                case .OFFSET;
                    return I.Coords + solve_instruction(I.Var[0]);

                case .BETWEEN;
                    return (solve_instruction(I.Var[0]) + solve_instruction(I.Var[1])) / 2;
            }
        }
    }

    assert(false);
    return {};
}

gcd :: (A: int, B: int) -> int {
    if B == 0 return A;
    return gcd(B, A % B);
}

lcm :: (A: int, B: int) -> int {
    return A / gcd(A, B) * B;
}

fraction :: struct {
    Num :int= 0;
    Den :int= 1;
};

new_matrix :: (Rows: int, Cols: int) -> [][]fraction {
    M := NewArray(Rows, []fraction);
    for R: 0..Rows - 1 {
        M[R] = NewArray(Cols, fraction);
    }
    return M;
}

free_matrix :: (M: [][]fraction) {
    for R: M {
        array_free(R);
    }
    array_free(M);
}

make_fraction :: (Num: int, Den := 1) -> fraction {
    if Num == 0 then return { 0, 1 };
    GCD := gcd(Num, Den);
    Num /= GCD;
    Den /= GCD;
    if Den < 0 {
        Num = -Num;
        Den = -Den;
    }
    return { Num, Den };
}

abs :: (F: fraction) -> fraction {
    return { abs(F.Num), abs(F.Den) };
}

operator * :: (A: fraction, B: fraction) -> fraction {
    return make_fraction(A.Num * B.Num, A.Den * B.Den);
}

operator / :: (A: fraction, B: fraction) -> fraction {
    return make_fraction(A.Num * B.Den, A.Den * B.Num);
}

operator - :: (A: fraction, B: fraction) -> fraction {
    LCM := lcm(A.Den, B.Den);
    AN := A.Num * (LCM / A.Den);
    BN := B.Num * (LCM / B.Den);
    return make_fraction(AN - BN, LCM);
}

compare :: (A: fraction, B: fraction) -> int {
    LCM := lcm(A.Den, B.Den);
    AN := A.Num * (LCM / A.Den);
    BN := B.Num * (LCM / B.Den);
    if AN < BN return -1;
    if AN > BN return  1;
    return 0;
}

operator <  :: (A: fraction, B: fraction) -> bool { return compare(A, B) <  0; };
operator <= :: (A: fraction, B: fraction) -> bool { return compare(A, B) <= 0; };
operator >  :: (A: fraction, B: fraction) -> bool { return compare(A, B) >  0; };
operator >= :: (A: fraction, B: fraction) -> bool { return compare(A, B) >= 0; };
operator == :: (A: fraction, B: fraction) -> bool { return compare(A, B) == 0; };
operator == :: (A: fraction, B: int) -> bool #symmetric { return compare(A, make_fraction(B)) == 0; };

gauss :: (M: [][]fraction) {
    H := 0; // Pivot row
    K := 0; // Pivot column

    swap_row :: (M: [][]fraction, I: int, J: int) {
        for K: 0..M[0].count - 1 {
            M[I][K], M[J][K] = M[J][K], M[I][K];
        }
    }

    while H < M.count && K < M[0].count {
        // Find the k-th pivot
        Pivot := abs(M[H][K]);
        PivotRow := H;
        for I: H + 1..M.count - 1 {
            if abs(M[I][K]) > Pivot {
                Pivot = abs(M[I][K]);
                PivotRow = I;
            }
        }

        if Pivot == 0 {
            K += 1; // No pivot in this column
        }
        else {
            if H != PivotRow {
                swap_row(M, H, PivotRow);
            }

            P := M[H][K];
            for I: K..M[0].count - 1 {
                M[H][I] /= P;
            }

            // elimination
            for R: H + 1..M.count - 1 {
                Factor := M[R][K];
                if Factor == 0 continue;

                for J: K..M[0].count - 1 {
                    M[R][J] -= M[H][J] * Factor;
                }
            }

            H += 1;
            K += 1;
        }
    }
}

backsubstitution :: (M: [][]fraction) -> [][2]fraction {
    Vars := NewArray(M[0].count, [2]fraction);
    RowI := M.count - 1;
    while RowI >= 0 {
        I := 0;
        Row := M[RowI];

        for J: 0..Row.count - 3 {
            if Row[J] != 0 {
                I = J;
                break;
            }
        }

        SumX := Row[Row.count - 2];
        SumY := Row[Row.count - 1];
        for J: I + 1..Row.count - 3 {
            if Row[J] != 0 {
                SumX -= Vars[J][0] * Row[J];
                SumY -= Vars[J][1] * Row[J];
            }
        }
        Vars[I][0] = SumX / Row[I];
        Vars[I][1] = SumY / Row[I];

        RowI -= 1;
    }

    return Vars;
}

solve_system :: (Target: string) -> [2]fraction {
    Vars: Table(string, int);

    count_variables :: (T: *Table(string, int), Target: string) {
        insert :: (T: *Table(string, int), Name: string, Target: string, Index: int) -> int {
            Entry, New := find_or_add(T, Name);
            if New {
                if Name == Target {
                    Entry.* = 0;
                } else {
                    Index += 1;
                    Entry.* = Index;
                }
            }
            return Index;
        }

        Index := 0;
        for I: Instructions {
            if I.Kind == {
                case .LOCATION;
                    Index = insert(T, I.Name, Target, Index);
                case .OFFSET;
                    Index = insert(T, I.Name, Target, Index);
                    Index = insert(T, I.Var[0], Target, Index);
                case .BETWEEN;
                    Index = insert(T, I.Name, Target, Index);
                    Index = insert(T, I.Var[0], Target, Index);
                    Index = insert(T, I.Var[1], Target, Index);
            }
        }
    }

    count_variables(*Vars, Target);

    Rows := Instructions.count;
    Cols := Vars.count + 2;

    M := NewArray(Rows, []fraction);
    for R: 0..Rows - 1 { M[R] = NewArray(Cols, fraction); }
    defer {
        for R: 0..Rows - 1 { array_free(M[R]); }
        array_free(M);
    }

    CX := Cols - 2;
    CY := Cols - 1;

    // Insert the instructions as equation into the system:
    // A is a (x, y)        ->               A = (x, y)
    // A is (x, y) from B   ->           A - B = (x, y)
    // A between B and C    -> A - (B - C) / 2 = (0, 0)

    for I, R: Instructions {
        if I.Kind == {
            case .LOCATION;
                CA := table_find_pointer(*Vars, I.Name).*;
                M[R][CA] = make_fraction(1);
                M[R][CX], M[R][CY] = make_fraction(I.Coords.X), make_fraction(I.Coords.Y);
            case .OFFSET;
                CA := table_find_pointer(*Vars, I.Name).*;
                CB := table_find_pointer(*Vars, I.Var[0]).*;
                M[R][CA] = make_fraction( 1);
                M[R][CB] = make_fraction(-1);
                M[R][CX], M[R][CY] = make_fraction(I.Coords.X), make_fraction(I.Coords.Y);
            case .BETWEEN;
                CA := table_find_pointer(*Vars, I.Name).*;
                CB := table_find_pointer(*Vars, I.Var[0]).*;
                CC := table_find_pointer(*Vars, I.Var[1]).*;
                M[R][CA] = make_fraction(1);
                M[R][CB] = make_fraction(-1, 2);
                M[R][CC] = make_fraction(-1, 2);
        }
    }

    gauss(M);
    Res := backsubstitution(M);

    Index := table_find_pointer(*Vars, Target).*;
    return Res[Index];
}

parse_instruction :: (Line: string) -> instruction {
    Found, Name, Rest := split_from_left(Line, " ");
    assert(Found);

    Res: instruction;
    Res.Name = Name;

    if begins_with(Rest, "is at ") {
        advance(*Rest, "is at ".count);
        Res.Kind = .LOCATION;
        Ok, XS, YS := split_from_left(Rest, ",");
        assert(Ok);
        Res.Coords.X, Ok = string_to_int(XS);
        assert(Ok);
        Res.Coords.Y, Ok = string_to_int(YS);
        assert(Ok);
    }
    else if begins_with(Rest, "is between ") {
        advance(*Rest, "is between ".count);
        Res.Kind = .BETWEEN;
        Ok, Var0, Var1 := split_from_left(Rest, " and ");
        assert(Ok);
        Res.Var[0] = Var0;
        Res.Var[1] = Var1;
    }
    else {
        assert(begins_with(Rest, "is "));
        advance(*Rest, "is ".count);
        Res.Kind = .OFFSET;
        PartsOk, Offset, Var := split_from_left(Rest, " from ");
        assert(PartsOk);
        Res.Var[0] = Var;

        Ok, XS, YS := split_from_left(Offset, ",");
        assert(Ok);
        Res.Coords.X, Ok = string_to_int(XS);
        assert(Ok);
        Res.Coords.Y, Ok = string_to_int(YS);
        assert(Ok);
    }

    return Res;
}

DebugPrint := false;

dprint :: (Format: string, Args: .. Any) {
    if DebugPrint {
        print(Format, ..Args);
    }
} @PrintLike;

