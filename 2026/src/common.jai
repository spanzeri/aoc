main :: () {
    solution1();
    solution2();
}

read_all_file_lines :: (FileName: string) -> []string {
    Content, FileOk := read_entire_file(FileName);
    assert(FileOk);

    Result := split(Content, "\n");
    if Result[Result.count - 1] == "" {
        return array_view(Result, 0, Result.count - 1);
    }
    return Result;
}

read_one_line_file :: (FileName: string) -> string {
    Content, Ok := read_entire_file(FileName);
    assert(Ok);

    if Content[Content.count - 1] == "\n" { Content = slice(Content, 0, Content.count - 1); }
    return Content;
}

ivec2 :: struct {
    X, Y: int;
}

operator + :: (A: ivec2, B: ivec2) -> ivec2 { return { A.X + B.X, A.Y + B.Y }; }
operator - :: (A: ivec2, B: ivec2) -> ivec2 { return { A.X - B.X, A.Y - B.Y }; }

scoped_timer :: () #expand {
    Start := current_time_monotonic();
    `defer {
        ElapsedNS, Ok := to_nanoseconds(current_time_monotonic() - Start);
        print("Took %ms\n", FormatFloat.{ value = ElapsedNS * 1.0e-6, trailing_width = 3 });
    }
}

copy_string_to_buffer :: (Buff: []u8, S: string) -> string {
    assert(Buff.count >= S.count);
    memcpy(Buff.data, S.data, S.count);
    return string.{S.count, Buff.data};
}

expect :: inline (S: string, A: string) -> string {
    assert(begins_with(S, A));
    return .{ data = S.data + A.count, count = S.count - A.count };
}

expect :: inline (S: string, A: u8) -> string {
    assert(S.count >= 1 && S[0] == A);
    return .{ data = S.data + 1, count = S.count - 1 };
}

match :: inline (S: *string, A: string) -> bool {
    if begins_with(S.*, A) {
        advance(S, A.count);
        return true;
    }
    return false;
}

match :: inline (S: *string, A: u8) -> bool {
    if S.count >= 1 && S.*[0] == A {
        advance(S, 1);
        return true;
    }
    return false;
}

parse_int :: inline (S: string) -> int, string {
    Val, Ok, Rem := string_to_int(S);
    assert(Ok);
    return Val, Rem;
}

#import "Basic";
#import "File";
#import "String";
#import "Sort";
#import "File";

