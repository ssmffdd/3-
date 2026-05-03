Program Lab3;
uses CRT, Math;
var 
  v: integer;
  a, b, h, appr_value: real;
  k: char;
  flagab, flagh: boolean;
  nSteps: integer;

function ReadReal(vivod: string): real;
var 
  error: integer;
  res: real;
  s: string;
begin
  repeat
    write(vivod);
    readln(s);
    Val(s, res, error);
    if error <> 0 then writeln('Неверный формат ввода. Введите число.');
  until error = 0;
  ReadReal := res;
end;

function Newton_Leibniz(x: real): real;
begin
  Newton_Leibniz := Power(x, 4)/4 - Power(x, 3)/3 + Power(x, 2) + 5*x;
end;

function Integral(x: real): real;
begin
  Integral := Power(x, 3) - Power(x, 2) + 2*x + 5;
end;

procedure CaseMenu();
var 
  menu: array[1..5] of string;
  str_a, str_b, str_h: string;
  i: integer;
begin
  Str(a:0:2, str_a);
  Str(b:0:2, str_b);
  Str(h:0:6, str_h);
  
  if flagab then 
    menu[1] := '1 - Ввести пределы интегрирования'
  else           
    menu[1] := '1 - Ввести пределы интегрирования   || Текущие значения a = ' + str_a + ', b = ' + str_b;
  
  if flagh then  
    menu[2] := '2 - Ввести шаг разбиения'
  else           
    menu[2] := '2 - Ввести шаг разбиения            || Текущее значение h = ' + str_h;
  
  menu[3] := '3 - Рассчитать значение интеграла по методу правых прямоугольников';
  menu[4] := '4 - Рассчитать погрешность';
  menu[5] := '0 - Завершение работы';
  
  CLRSCR;
  for i := 1 to 5 do
  begin
    if (i mod 5) = v then 
      TextColor(9);
    writeln(menu[i]);
    TextColor(15);
  end;
  writeln();
  writeln('f(x) = x^3 - x^2 + 2x + 5');
  writeln('f(x) = 0 при x = -1.189...');
  writeln();
end;

procedure Vvod();
begin
  repeat
    a := ReadReal('Введите нижний предел a = ');
    b := ReadReal('Введите верхний предел b = ');    
    
    if a > b then 
      writeln('Верхний предел должен быть больше нижнего');
    
    if b < -1.189 then 
      writeln('Функция отрицательна на всем интервале');    
  until (a <= b) and (b >= -1.189);
  
  if a < -1.189 then 
    a := -1.189;
  
  flagab := false;
  flagh := true;
  CaseMenu();
end;

procedure Step();
var
  response: char;
  maxSteps: integer;
begin
  if flagab then
  begin
    writeln('Ошибка: сначала задайте пределы интегрирования!');
    writeln('Нажмите Enter для продолжения...');
    readln;
    exit;
  end;
  
  repeat
    h := ReadReal('Введите шаг h = ');
    
    if b - a = 0 then 
    begin 
      h := 0; 
      flagh := false; 
      exit; 
    end
    else if h <= 0 then 
      writeln('Ошибка: шаг должен быть положительным')
    else if h > (b - a) then
      writeln('Ошибка: шаг не должен быть больше длины интервала')
    else if h < 1e-10 then
      writeln('Ошибка: шаг слишком мал. Минимальный шаг: 1e-10')
    else
    begin
      nSteps := Trunc((b - a) / h) + 1;
      maxSteps := 1000000;
      
      if nSteps > maxSteps then
      begin
        writeln('Внимание: количество шагов очень велико (', nSteps, ').');
        writeln('Это может занять много времени. Максимум рекомендуется: ', maxSteps);
        write('Продолжить? (y/n): ');
        readln(response);
        if (response = 'y') or (response = 'Y') then
          break
        else
          continue;
      end
      else
        break;
    end;
  until false;
  
  flagh := false;
  CaseMenu();
end;

procedure RightRectangle();
var 
  i: integer;
  sum, t, step_width, max_value: real;
begin
  if flagab then 
  begin 
    writeln('Не заданы пределы интегрирования');
    writeln('Нажмите Enter для продолжения...');
    readln;
    exit; 
  end;
  
  if flagh then 
  begin 
    writeln('Не задан шаг разбиения');
    writeln('Нажмите Enter для продолжения...');
    readln;
    exit; 
  end;
  
  if b - a = 0 then
  begin
    appr_value := 0;
    writeln('Интеграл равен 0 (пределы равны)');
    writeln('Нажмите Enter для продолжения...');
    readln;
    CaseMenu();
    exit;
  end;

  sum := 0.0;
  max_value := 1e30; // Максимальное допустимое значение
  
  for i := 1 to nSteps do
  begin
    t := a + i * h;
    if t > b then 
    begin
      t := b;
      step_width := t - (a + (i-1)*h);
    end
    else
      step_width := h;
    sum := sum + step_width * Integral(t);
    
    // Проверка на переполнение (простая версия без IsInfinite)
    if (sum > max_value) or (sum < -max_value) then
    begin
      writeln('Ошибка: сумма стала слишком большой, возможно переполнение!');
      appr_value := 0;
      writeln('Нажмите Enter для продолжения...');
      readln;
      CaseMenu();
      exit;
    end;
  end;
  
  appr_value := sum;  
  CaseMenu();
end;

procedure Pogreshnost();
var 
  real_value, abs_acc, otn_acc: real;
begin
  if flagab or flagh then
  begin
    writeln('Сначала вычислите интеграл!');
    writeln('Нажмите Enter для продолжения...');
    readln;
    exit;
  end;
  
  if b - a = 0 then
  begin
    writeln('Пределы равны, погрешность = 0');
    writeln('Нажмите Enter для продолжения...');
    readln;
    CaseMenu();
    exit;
  end;
  
  RightRectangle();
  
  real_value := Newton_Leibniz(b) - Newton_Leibniz(a);
  writeln('Iпр.пр. = ', appr_value:0:10);
  writeln('I = ', real_value:0:10);
  
  abs_acc := Abs(real_value - appr_value);
  writeln('Абсолютная погрешность: ', abs_acc:0:10);
  
  if appr_value <> 0 then 
  begin
    otn_acc := abs_acc / Abs(appr_value) * 100;
    writeln('Относительная погрешность, %: ', otn_acc:0:6);
  end
  else
    writeln('Относительная погрешность: не определена');
  
  writeln('Нажмите Enter для продолжения...');
  readln;
  CaseMenu();
end;

procedure KeyDown(key: char);
begin
  case key of
    '&': v := (v + 4) mod 5;
    '(': v := (v + 1) mod 5;
    #13:
      case v of
        0: Halt;
        1: Vvod();
        2: Step();
        3:
          begin 
            RightRectangle(); 
            if not flagab and not flagh then
            begin
              writeln('Iпр.пр. = ', appr_value:0:10);
              writeln('Нажмите Enter для продолжения...');
              readln;
            end;
          end;
        4:
          begin
            Pogreshnost();
            readln;
          end;
      end;
  end;
  CaseMenu();
end;

begin
  v := 1;
  flagab := true;
  flagh := true;
  a := 0.0;
  b := 1.0;
  h := 0.1;
  nSteps := 10;
  appr_value := 0.0;
  
  CaseMenu();
  
  while true do
  begin
    k := readkey;
    KeyDown(k);
  end;
end.
