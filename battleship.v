// DO NOT MODIFY THE MODULE NAMES, SIGNAL NAMES, SIGNAL PROPERTIES
//Sinan Altıntuğ - Berkay Bilici
module battleship (
  input            clk  ,
  input            rst  ,
  input            start,
  input      [1:0] X    ,
  input      [1:0] Y    ,
  input            pAb  ,
  input            pBb  ,
  output reg [7:0] disp0,
  output reg [7:0] disp1,
  output reg [7:0] disp2,
  output reg [7:0] disp3,
  output reg [7:0] led
);

/* Your design goes here. */

  reg [3:0] cState; // CState
  reg [15:0] mapA; // B ship placement
  reg [15:0] mapB; // A ship placement
  reg [2:0] Score_A; // score counter of A
  reg [2:0] Score_B; // score counter of B
  reg [6:0] timer; // timer for display 
  reg [1:0] input_count_A; // input counter of A
  reg [1:0] input_count_B; // input counter of B
  reg [2:0] Win_Point_A;
  reg [2:0] Win_Point_B;
  reg [1:0] last_round_b; 
  reg Z; // sink flag

  parameter IDLE = 4'b0000; 
  parameter SHOW_A = 4'b0001; 
  parameter A_IN = 4'b0010; 
  parameter ERROR_A = 4'b0011; 
  parameter SHOW_B = 4'b0100; 
  parameter B_IN = 4'b0101; 
  parameter ERROR_B = 4'b0110; 
  parameter SHOW_SCORE = 4'b0111; 
  parameter A_SHOOT = 4'b1000; 
  parameter A_SINK = 4'b1001; 
  parameter SHOW_A_WINS = 4'b1010;
  parameter A_WIN = 4'b1011; 
  parameter B_SHOOT = 4'b1100; 
  parameter B_SINK = 4'b1101; 
  parameter SHOW_B_WINS = 4'b1110;
  parameter B_WIN = 4'b1111; 
  parameter SSD_I = 8'b00110000;
  parameter SSD_D = 8'b01011110;
  parameter SSD_L = 8'b00111000;
  parameter SSD_E = 8'b01111001;
  parameter SSD_A = 8'b01110111;
  parameter SSD_EMPTY = 8'b00000000;
  parameter SSD_1 = 8'b00000110;
  parameter SSD_2 = 8'b01011011;
  parameter SSD_3 = 8'b01001111;
  parameter SSD_4 = 8'b01100110;
  parameter SSD_R = 8'b01010000;
  parameter SSD_o = 8'b01011100;
  parameter SSD_tire = 8'b01000000;
  parameter SSD_b = 8'b01111100;
  parameter SSD_0 = 8'b00111111;
  always @(*)begin
    
    led   = 8'b10011001;
    disp3 = SSD_EMPTY;
    disp2 = SSD_EMPTY;
    disp1 = SSD_EMPTY;
    disp0 = SSD_EMPTY;
    if(rst) begin
      led = 8'b10011001; // 7 4 3 0
      disp3 = SSD_I; disp2 = SSD_D; disp1 = SSD_L; disp0 = SSD_E; //display idle
    end
    case (cState)
      IDLE:begin
        disp3 = SSD_I; disp2 = SSD_D; disp1 = SSD_L; disp0 = SSD_E; // display IDLE
        led = 8'b10011001;
      end
    
      SHOW_A:begin
        disp3 = SSD_A; // A
        disp2 = SSD_EMPTY; disp1 = SSD_EMPTY; disp0 = SSD_EMPTY; // empty ssds
        led = 8'b10011001;
      end
      A_IN:begin
        disp3 = SSD_EMPTY; disp2 = SSD_EMPTY;
        case(X)
          2'b00: disp1 = SSD_1; 2'b01: disp1 = SSD_2; 2'b10: disp1 = SSD_3; 2'b11: disp1 = SSD_4; // displau 1 2 3 4
          default: disp1 = SSD_EMPTY;
        endcase  
        case(Y)    
            2'b00: disp0 = SSD_1; 2'b01: disp0 = SSD_2; 2'b10: disp0 = SSD_3; 2'b11: disp0 = SSD_4; // display 1 2 3 4
            default: disp0 = SSD_EMPTY;
        endcase
            
        led = {2'b10, input_count_A ,4'b0000};
      end
      ERROR_A:begin
        led = 8'b10011001; // leds 7 4 3 0 open
        disp3 = SSD_E; disp2 = SSD_R; disp1 = SSD_R; disp0 = SSD_o; // we wrote ERRO
      end
      SHOW_B:begin
        led = 8'b10011001; // 7 4 3 0
        disp3 = SSD_b; // b
        disp2 = SSD_EMPTY; disp1 = SSD_EMPTY; disp0 = SSD_EMPTY;
      end
      B_IN:begin
        disp3 = SSD_EMPTY; 
        disp2 = SSD_EMPTY; 

        case (X) //  display 1 for all cases
          2'b00: disp1 = SSD_1; 2'b01: disp1 = SSD_2; 2'b10: disp1 = SSD_3; 2'b11: disp1 = SSD_4; // display 1 2 3 4
          default: disp1 = SSD_EMPTY; 
        endcase

        case (Y) //  display 0 for all cases
          2'b00: disp0 = SSD_1; 2'b01: disp0 = SSD_2;  2'b10: disp0 = SSD_3;  2'b11: disp0 = SSD_4; // display 1 2 3 4
          default: disp0 = SSD_EMPTY; 

        endcase

        led = {2'b00, input_count_A, input_count_B, 2'b01}; // bit 8 and 7 are 0, first two are 0 and 1, 5 and 4 according to input a and 3 ans 2 according to b
      end
      ERROR_B:begin
        led = 8'b10011001; // 7, 4, 3, 0 open
        disp3 = SSD_E; disp2 = SSD_R; disp1 = SSD_R; disp0 = SSD_o; // type ERRO
      end
      SHOW_SCORE:begin
        led = 8'b10011001; // 7 4 3 0 
        disp3 = SSD_EMPTY; disp2 = SSD_0; disp1 = SSD_tire; disp0 = SSD_0; // left is emtpy rest is 0-0
      end
      A_SHOOT:begin
        disp3 = SSD_EMPTY; disp2 = SSD_EMPTY; 

        case (X) // all the cases for display 1
          2'b00: disp1 = SSD_1; 2'b01: disp1 = SSD_2; 2'b10: disp1 = SSD_3; 2'b11: disp1 = SSD_4; // display  1 2 3 4
          default: disp1 = SSD_EMPTY; 
          endcase

        case (Y) // all the cases for display 0
          2'b00: disp0 = SSD_1; 2'b01: disp0 = SSD_2; 2'b10: disp0 = SSD_3; 2'b11: disp0 = SSD_4; // display 1 2 3 4
          default: disp0 = SSD_EMPTY; 
        endcase

        led = {2'b10, input_count_A, input_count_B, 2'b00};
      end
      A_SINK:begin
        disp3 = SSD_EMPTY; 

        case (Score_A) // all the cases for display 2
            3'b000: disp2 = SSD_0; 3'b001: disp2 = SSD_1; 3'b010: disp2 = SSD_2; 3'b011: disp2 = SSD_3; 3'b100: disp2 = SSD_4; // display 0 1 2 3 4
            default: disp2 = SSD_EMPTY; 

        endcase

       disp1 = SSD_tire; // -

      case (Score_B) // all the cases for display 0
            3'b000: disp0 = SSD_0; 3'b001: disp0 = SSD_1; 3'b010: disp0 = SSD_2; 3'b011: disp0 = SSD_3; 3'b100: disp0 = SSD_4; // display 0 1 2 3 4
            default: disp0 = SSD_EMPTY; 

      endcase
      if (Z) led = 8'b11111111; 
      else led = 8'b00000000; 

      end
      B_SHOOT:begin
        disp3 = SSD_EMPTY; disp2 = SSD_EMPTY; 

        case (X) 
            2'b00: disp1 = SSD_1; 2'b01: disp1 = SSD_2; 2'b10: disp1 = SSD_3; 2'b11: disp1 = SSD_4; // display 1 2 3 4
            default: disp1 = SSD_EMPTY; 
        endcase

        case (Y) 
            2'b00: disp0 = SSD_1; 2'b01: disp0 = SSD_2;  2'b10: disp0 = SSD_3;  2'b11: disp0 = SSD_4; // displpay 1 2 3 4
            default: disp0 = SSD_EMPTY; 
        endcase

        led = {2'b00, input_count_A ,input_count_B, 2'b01}; // Set 7th bit 1 and 5 and 4 accoridng to counter of A 3 and 2 leds according to counter of B
      end
      B_SINK:begin
        disp3 = SSD_EMPTY;

        case (Score_A) //  display 2 for all cases
            3'b000: disp2 = SSD_0;  3'b001: disp2 = SSD_1;  3'b010: disp2 = SSD_2;  3'b011: disp2 = SSD_3;  3'b100: disp2 = SSD_4; // display 0 1 2 3 4
        default: disp2 = SSD_EMPTY; 

        endcase

          disp1 = SSD_tire; // Display -

        case (Score_B) //  display 0 for all cases
            3'b000: disp0 = SSD_0; 3'b001: disp0 = SSD_1; 3'b010: disp0 = SSD_2; 3'b011: disp0 = SSD_3; 3'b100: disp0 = SSD_4; // display 0 1 2 3 4. 
        default: disp0 = SSD_EMPTY; 
        endcase
        if (Z) led = 8'b11111111; 
        else led = 8'b00000000;
      end
      SHOW_A_WINS:
      begin
        disp3 = SSD_EMPTY;
        case (Win_Point_A) // all the cases for display 1
        2'b00: disp2 = SSD_0; 2'b01: disp2 = SSD_1; 2'b10: disp2 = SSD_2; 
        default: disp2 = SSD_EMPTY; 
        endcase
        disp1 = SSD_tire; // Display -
      case (Win_Point_B) // all the cases for display 0
        2'b00: disp0 = SSD_0; 2'b01: disp0 = SSD_1; 2'b10: disp0 = SSD_2; 
        default: disp0 = SSD_EMPTY; 
      endcase
      end
      SHOW_B_WINS:
      begin
        disp3 = SSD_EMPTY;
        case (Win_Point_A) // all the cases for display 1
        2'b00: disp2 = SSD_0; 2'b01: disp2 = SSD_1; 2'b10: disp2 = SSD_2; 
        default: disp2 = SSD_EMPTY; 
        endcase
        disp1 = SSD_tire; // Display -
      case (Win_Point_B) // all the cases for display 0
        2'b00: disp0 = SSD_0; 2'b01: disp0 = SSD_1; 2'b10: disp0 = SSD_2;
        default: disp0 = SSD_EMPTY; 
      endcase
      end
      A_WIN:begin
        disp3 = SSD_EMPTY; // A
        case (Win_Point_A) // all the cases for display 1
        2'b00: disp2 = SSD_0; 2'b01: disp2 = SSD_1; 2'b10: disp2 = SSD_2; 
        default: disp2 = SSD_EMPTY; 
        endcase
        disp1 = SSD_tire; // Display -
      case (Win_Point_B) // all the cases for display 0
        2'b00: disp0 = SSD_0; 2'b01: disp0 = SSD_1; 2'b10: disp0 = SSD_2;
        default: disp0 = SSD_EMPTY; 
      endcase
      if (Z) led = 8'b11111111; 
      else led = 8'b00000000;
      end
      B_WIN:begin
        disp3 = SSD_b; // b
        case (Win_Point_A) // all the cases for display 1
        2'b00: disp2 = SSD_0; 2'b01: disp2 = SSD_1; 2'b10: disp2 = SSD_2; 
        default: disp2 = SSD_EMPTY; 
        endcase
        disp1 = SSD_tire; // Display -
      case (Win_Point_B) // all the cases for display 0
        2'b00: disp0 = SSD_0; 2'b01: disp0 = SSD_1; 2'b10: disp0 = SSD_2;
        default: disp0 = SSD_EMPTY; 
      endcase
        if (Z) led = 8'b11111111; 
        else led = 8'b00000000; 
      end
      
      default: begin
        led = 8'b10011001; // 7 4 3 0
        disp3 = SSD_I; disp2 = SSD_D; disp1 = SSD_L; disp0 = SSD_E; // display IDLE
      end
    endcase
  end


  always@(posedge clk) begin
    if (rst)begin
      Z <= 0;
      input_count_A <= 0; input_count_B <= 0;
      mapA <= 0; mapB <= 0;
      Score_A <= 0; Score_B <= 0;
      Win_Point_A <= 0; Win_Point_B <= 0;
      timer <= 0;
      cState <= IDLE; // we set current state as IDLE
      last_round_b <= 0;
    end
    else begin
      case(cState)

        IDLE:
        begin
          if (start) cState <= SHOW_A; // we set current state as Show A
          else cState <= IDLE;  // we set current state as IDLE
        end

        SHOW_A:
        begin
          
          if (timer <50) begin 
            timer <= timer + 1;
            cState <= SHOW_A; // we set current state as Show A
          end
          else cState <= A_IN; // we set current state as A in
        end

        A_IN:
        begin
          timer <= 0;
          if (pAb) 
          begin
            if (mapA[{Y,X}] == 1'b1) cState <= ERROR_A; // we set current state as error A
            else begin 
              if (input_count_A > 2) begin
                mapA[{Y,X}] <= 1'b1;
                if (input_count_B < 2) begin
                  cState <= SHOW_B;
                end
                else begin
                cState <= SHOW_SCORE; // we set current state as Show B
                end
              end
              else 
                begin
                  mapA[{Y,X}] <= 1'b1;
                  input_count_A <= input_count_A + 1;
                  cState <= A_IN; // we set current state as A in
              end
            end
          end
          else cState <= A_IN; // we set current state as A in
        end

        ERROR_A:
        begin
          if (timer <50) 
          begin 
            cState <= ERROR_A; // we set current state as errorA
            timer <= timer + 1;
            
          end
          else cState <= A_IN; // we set current state as A in
        end

        SHOW_B:
        begin
          if (timer <50) 
          begin 
            
            cState <= SHOW_B; // we set current state as B show
            timer <= timer + 1;
            
          end
          else cState <= B_IN; // we set current state as B in
        end

        B_IN:
        begin
          
          timer <= 0;

          if (pBb) 
          begin
            if (mapB[{Y,X}] == 1'b1) cState <= ERROR_B; // we set current state as Error B
            else begin 
              if (input_count_B > 2) begin
                mapB[{Y,X}] <= 1'b1;
                if (input_count_A < 3) begin
                  cState <= SHOW_A;
                end
                else begin
                cState <= SHOW_SCORE;
                end
              end
              else begin
                mapB[{Y,X}] <= 1'b1;
                input_count_B <= input_count_B + 1;
                cState <= B_IN; // we set current state as Bin
              end
            end
          end
          else cState <= B_IN; // we set current state as Bin
        end
      
        ERROR_B:
        begin
          
          
          if (timer <50) 
          begin 
            cState <= ERROR_B; // we set current state as  error for b
            timer <= timer + 1;
            
          end
          else cState <= B_IN; // we set current state as BIN
        end
        
        SHOW_SCORE:
        begin
          
          input_count_B <= 0;
          input_count_A <= 0; 
          
          
          
          if (timer <50) 
          begin 
            
            cState <= SHOW_SCORE; // we set current state as show score
            timer <= timer + 1; // add 1 clk cycle to timer
            
          end
          else begin 
            if(last_round_b == 1)begin
              cState <= B_SHOOT;
            end
            else begin
               cState <= A_SHOOT; // we set current state as  a shoot
            end
           
          end
        end

        A_SHOOT:
        begin
           // Set 7th bit 1 and 5 and 4 accoridng to counter of A 3 and 2 
          timer <= 0;

          if (pAb) 
          begin
            if (mapB[{Y,X}] == 1'b1) 
            begin
              
              mapB[{Y,X}] <= 0;
              
              
              Score_A <= Score_A + 1;
              Z <= 1; 
              input_count_A <= input_count_A + 1;
              cState <= A_SINK; // we set current state as  A sink

            end
            else 
            begin
              Score_A <= Score_A;
              Z <= 0;
              cState <= A_SINK; // we set current state as  A sink
            end
          end
          else cState <= A_SHOOT; // we set current state as  a shoot
        end

        A_SINK:
        begin
          

          if (timer <50) 
          begin 
            
            cState <= A_SINK; // we set current state as  a sink
            timer <= timer + 1; // add 1 to timer as clk
            
            
          end
          else begin
            if (Score_A > 3) begin
              timer <= 0;
              Win_Point_A <= Win_Point_A +1;
              cState <= SHOW_A_WINS;
            end  // we set current state as  A win
            else cState <= B_SHOOT; // we set current state as B shoot
          end

        end

        B_SHOOT:
        begin
          
          timer <= 0;

          if (pBb)
           begin
            if (mapA[{Y,X}] == 1'b1) 
            begin
              
              input_count_B <= input_count_B + 1;
              mapA[{Y,X}] <= 0;
              
              Score_B <= Score_B + 1;
              Z <= 1;
              
              
              cState <= B_SINK; // we set current state as B sink
            end
            else 
            begin
              
              cState <= B_SINK; // we set current state as B sink
              Score_B <= Score_B;
              Z <= 0;
              
            end
          end
          else cState <= B_SHOOT; // we set current state as B shoot
        end

        B_SINK:
        begin
          

          if (timer <50) 
          begin 
            
            cState <= B_SINK; // we set current state as B sink
            timer <= timer + 1;
            
             
          end
          else begin
            if (Score_B > 3) begin
              timer <= 0;
              Win_Point_B <= Win_Point_B +1;
              cState <= SHOW_B_WINS; 
            end// we set current state as Bwin
            else cState <= A_SHOOT; // we set current state as A shoot
          end

        end

        SHOW_A_WINS:
        begin
          if (Win_Point_A == 2) begin
            cState <= A_WIN;
          end
          else begin
            if(timer<= 50)begin
              timer <= timer +1;
              cState <= SHOW_A_WINS;

            end
            if (timer > 48) begin
              input_count_A <= 0; input_count_B <= 0;
              mapA <= 0; mapB <= 0;
              Score_A <= 0; Score_B <= 0;
              timer <= 0;
              last_round_b <= 0;
              cState <= SHOW_A; // we set current state as A in
            end
          end      
        end
        SHOW_B_WINS:begin
          if (Win_Point_B == 2) begin
            cState <= B_WIN;
          end
          else begin
            if(timer<= 50)begin
              timer <= timer +1;
              cState <= SHOW_B_WINS;

            end
            if (timer > 48) begin
              input_count_A <= 0; input_count_B <= 0;
              mapA <= 0; mapB <= 0;
              Score_A <= 0; Score_B <= 0;
              timer <= 0;
              last_round_b <= 1;
              cState <= SHOW_B; // we set current state as A in
            end
          end      
        end
        A_WIN:
        begin
          if (Z) 
          begin
            cState <= A_WIN; // we set current state as Awin
            Z <= 0; //set z as 0
            
          end
          else 
          begin
            
            cState <= A_WIN; // we set current state as Awin
            Z <= 1; // set z as 1
            
          end

        end

        B_WIN:
        begin
          if (Z) 
          begin
            cState <= B_WIN;// we set current state as Bwin
            Z <= 0; // set z as 0
            
          end

          else 
          begin
            cState <= B_WIN;// we set current state as Bwin
            Z <= 1; // set z as 1
            
          end
        end
      endcase
    end
  end
endmodule