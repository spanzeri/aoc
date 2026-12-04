solution1 :: () {
    scoped_timer();
    Barcodes := read_all_file_lines("data/input04.txt");
    Res := 0;

    for B: Barcodes {
        Best := B.count;
        for I: 1..B.count - 1 {
            if does_match(slice(B, 0, I), slice(B, I, B.count - I)) {
                Best = I;
                break;
            }
        }
        // print("For barcode: % - % instructions\n", B, Best);
        Res += Best;
    }

    print("Day 04 - Solution 1: %\n", Res);
}

Buff :[20000]u8= ---;

does_match :: (Sub: string, Rest: string) -> bool {
    R := Rest;
    S := copy_string_to_buffer(Buff, Sub);

    while R.count > 0 {
        for I: 0..min(R.count, S.count) - 1 {
            if S[I] == "?" && R[I] != "?" {
                S[I] = R[I];
            }
            else if (S[I] != R[I] && R[I] != "?") {
                return false;
            }
        }
        R = slice(R, S.count, max(R.count - S.count, 0));
    }

    return true;
}

solution2 :: () {
    scoped_timer();
    Barcodes := read_all_file_lines("data/input04.txt");
    SB: String_Builder;
    defer reset(*SB);
    for B: Barcodes {
        append(*SB, B);
    }

    B := builder_to_string(*SB);

    Best := B.count;
    for I: 1..B.count - 1 {
        if does_match(slice(B, 0, I), slice(B, I, B.count - I)) {
            Best = I;
            break;
        }
    }

    print("Day 04 - Solution 2: %\n", Best);
}

#import "String";

