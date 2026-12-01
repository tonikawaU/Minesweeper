program minesweeper;
uses crt;

const
	KEY_LEFT = -75;
	KEY_RIGHT = -77;
	KEY_UP = -72;
	KEY_DOWN = -80;
	KEY_ESCAPE = 27;
	KEY_X = 120;
	KEY_SPACE = 32;
	
	EDGE_LENGTH = 9;

type
	Cell = Record
		Exploded, Mined, FlaggedMistaken, Flagged, Hidden: boolean;
		Digit: 0..8;
	end;
	Field = array [1..EDGE_LENGTH] of array [1..EDGE_LENGTH] of Cell;

var
	SaveTextAttr: integer;
	MineField: Field;
	Left_Edge: integer;
	Up_Edge: integer;
	c: integer;
	CX, CY: integer; { позиция курсора в клетках поля }

procedure Init();
begin
	SaveTextAttr := TextAttr;
	Left_Edge := (ScreenWidth - EDGE_LENGTH * 2) div 2 + 1;
	Up_Edge := (ScreenHeight - EDGE_LENGTH) div 2 + 1;
	CX := 1;
	CY := 1
end;
 
function RandomBoolean(): boolean;
begin
	RandomBoolean := random(EDGE_LENGTH) = 1
end;

procedure GetKey(var CODE: integer);
var
	symbol: char;
begin
	symbol := ReadKey;
	if symbol = #0 then
	begin
		symbol := ReadKey;
		CODE := -ord(symbol)
	end
	else
		CODE := ord(symbol)
end;

procedure GotoXY_F(X, Y: integer); {перемещение внутри поля относительно всего окна терминала}
begin
	GotoXY((X - 1) * 2 + Left_Edge, Y + Up_Edge - 1)
end;

procedure SetField(var F: Field); {Только данные, ничего не рисует}
var
	x, y: integer;
begin
	for y := 1 to EDGE_LENGTH do
		for x := 1 to EDGE_LENGTH do
		begin
			F[y][x].Mined := RandomBoolean;
			F[y][x].Hidden := True;
			F[y][x].FlaggedMistaken := False;
			F[y][x].Flagged := False;
			F[y][x].Exploded := False;
			F[y][x].Digit := 0
		end
end;

procedure DigitBorderValidationAndMineCounting(x, y: integer; var F: Field; var res: word);
begin
	res := 0;
	if (y > 1) and (x > 1) then
		if F[y - 1][x - 1].Mined then
		res := res + 1;
	if (y > 1) then
		if F[y - 1][x].Mined then
			res := res + 1;
	if (y > 1) and (x < EDGE_LENGTH) then
		if F[y - 1][x + 1].Mined then
			res := res + 1;
	if (x > 1) then
		if F[y][x - 1].Mined then
			res := res + 1;
	if (x < EDGE_LENGTH) then
		if F[y][x + 1].Mined then
			res := res + 1;
	if (y < EDGE_LENGTH) and (x > 1) then
		if F[y + 1][x - 1].Mined then
			res := res + 1;
	if (y < EDGE_LENGTH) then
		if F[y + 1][x].Mined then
			res := res + 1;
	if (y < EDGE_LENGTH) and (x < EDGE_LENGTH) then
		if F[y + 1][x + 1].Mined then
			res := res + 1;
end;

procedure PrintDigit(x, y: integer; var F: Field);
begin	

	if F[y][x].Digit = 1 then
		TextColor(Cyan)
	
	else if F[y][x].Digit = 2 then
		TextColor(Yellow)
	
	else if F[y][x].Digit = 3 then
		TextColor(Red)
	
	else if F[y][x].Digit = 4 then
		TextColor(Magenta)
	
	else if F[y][x].Digit = 5 then
		TextColor(LightMagenta)
	
	else if F[y][x].Digit = 6 then
		TextColor(Brown)
	
	else if F[y][x].Digit = 7 then
		TextColor(DarkGray)
		
	else if F[y][x].Digit = 8 then
		TextColor(LightGreen)
		
	else if F[y][x].Digit = 0 then
		begin
			write('  ');
			exit;
		end;
	write(F[y][x].Digit, ' ')
end;

{ Только рисует, данные не меняет }
procedure FieldUpdate(var F: Field);
var
	x, y: integer;
begin
	for y := 1 to EDGE_LENGTH do
		for x := 1 to EDGE_LENGTH do
		begin
			GotoXY_F(x, y);
			if (x = CX) and (y = CY) then {меняет лищь аттрибут, процесс написания клетки идет после}
			begin
				TextBackground(LightGray);
				TextColor(Black)
			end;

			if F[y][x].Flagged then {1}
				write('|''')			
			else if F[y][x].Hidden then {2}
				write('[]')
			else {3}
				PrintDigit(x, y, F);
			TextColor(LightGray);
			TextBackground(Black)
		end;
	GotoXY(1, 1)
end;

{ Только меняет CX и CY, экран не трогает }
procedure Navigation(OPTION: integer; var g_CX, g_CY: integer);
begin
	case OPTION of
		KEY_LEFT:
			if g_CX > 1 then
				g_CX := g_CX - 1;
		KEY_RIGHT:
			if g_CX < EDGE_LENGTH then
				g_CX := g_CX + 1;
		KEY_UP:
			if g_CY > 1 then
				g_CY := g_CY - 1;
		KEY_DOWN:
			if g_CY < EDGE_LENGTH then
				g_CY := g_CY + 1
	end
end;

function CountHidden(var F: Field): boolean;
var
	x, y, Hid, Min: integer;
begin
	Hid := 0;
	Min := 0;
	CountHidden := False;
	for y := 1 to EDGE_LENGTH do
		for x := 1 to EDGE_LENGTH do
		begin
			if F[y][x].Hidden then
				Hid := Hid + 1;
			if F[y][x].Mined then
				Min := Min + 1;
		end;
	CountHidden := Hid = Min
end;

procedure GameOver(cx, cy: integer; var F: Field);
var
	x, y: integer;
begin
	for y := 1 to EDGE_LENGTH do
		for x := 1 to EDGE_LENGTH do
		begin
			GotoXY_F(x, y);
			if F[y][x].Exploded then
			begin
				TextBackground(Red);
				TextColor(Black);
				write('BM');
				TextAttr := SaveTextAttr
			end
			else if F[y][x].FlaggedMistaken then
			begin
				TextBackground(Red);
				TextColor(Black);
				write('|''');
				TextAttr := SaveTextAttr				
			end
			else if F[y][x].Flagged then
				write('|''')
			else if F[y][x].Mined then
				write('BM')
			else if F[y][x].Digit >= 8 then
				PrintDigit(x, y, F)
			else if F[y][x].Hidden then
				write('  ')
		end;
	if CountHidden(F) then
	begin
		GotoXY_F(EDGE_LENGTH div 2 - 3, EDGE_LENGTH + 2);
		Write('Game Over, You Win!');
		GotoXY_F(EDGE_LENGTH div 2 - 4, EDGE_LENGTH + 4);
		Write('Press any key to quit.');
		GetKey(x);
		Halt(0)
	end
	else
		GotoXY_F(EDGE_LENGTH div 2 - 3, EDGE_LENGTH + 2);
		Write('Game Over, You Lose.');
		GotoXY_F(EDGE_LENGTH div 2 - 4, EDGE_LENGTH + 4);
		Write('Press any key to quit.');
		GetKey(x);
		Halt(0)
end;

procedure Keys(OPTION, x, y: integer; var F: Field);
var
	l_Keys_res: word;
begin

	case OPTION of 
		KEY_X:
		begin
			if (not F[y][x].Flagged) and (not F[y][x].Mined) then
			begin
				F[y][x].Hidden := False;
				DigitBorderValidationAndMineCounting(x, y, F, l_Keys_res);
				F[y][x].Digit := l_Keys_res
			end;
			if F[y][x].Mined then
			begin
				F[y][x].Exploded := True;
				GameOver(x, y, F)
			end;
		end;
		KEY_SPACE:
			if F[y][x].Hidden then
			begin
				F[y][x].Flagged := not F[y][x].Flagged;
				if (not F[y][x].Mined) and F[y][x].Flagged then
					F[y][x].FlaggedMistaken := True
				else if F[y][x].Mined or not F[y][x].Flagged then
					F[y][x].FlaggedMistaken := False
			end;
	end
end;

begin
	Init;
	randomize;
	SetField(MineField);
	clrscr;
	repeat
		if CountHidden(MineField) then
			GameOver(CX, CY, MineField);
		FieldUpdate(MineField);
		GetKey(c);
		Navigation(c, CX, CY);
		Keys(c, CX, CY, MineField)
	until c = KEY_ESCAPE;
	TextAttr := SaveTextAttr;
	clrscr
end.


