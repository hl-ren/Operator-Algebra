outfile = FileNameJoin[{Directory[], "tests", "script_case_output.txt"}];
val = 2 + 3;
poly = Expand[(x + y)^2];

str = OpenWrite[outfile, PageWidth -> 100];
WriteString[str, "val=", ToString[val, InputForm], "\n"];
WriteString[str, "poly=", ToString[poly, InputForm], "\n"];
Close[str];
