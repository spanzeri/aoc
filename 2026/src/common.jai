main :: () {
    solution1();
    solution2();
}

read_all_file_lines :: (FileName: string) -> []string {
    Content, FileOk := read_entire_file(FileName);
    assert(FileOk);

    return split(Content, "\n");
}

#import "Basic";
#import "File";
#import "String";
#import "Sort";

