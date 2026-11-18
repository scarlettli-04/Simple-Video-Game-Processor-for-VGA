# Simple Video Game Processor for VGA
Simple Video Game Processor for VGA project using Xilinx ISE CAD system and hardware evaluation platform based on Xilinx Spartan-3E FPGA.

## Project Specifications
The Simple Video-Game Processor (SVGP) should provide:
1. Static video-frame – game field in green color with white borders.
2. Dynamic elements:  
   i) yellow “ball” which can “fly” on the field between the borders reflecting from borders and from players  
   ii) players in “blue” and “pink” colors which can move up and down being controlled by switches on the board accordingly.
3. Behaviour:  
   i) when ball hits the boarder or “player” it changes its trajectory as of +90 angular degrees according to the direction of hit (e.g. from down to up when hitting the bottom border, etc.).  
   ii) when ball pass the “gate” on left or right hand side it changes it color to red and disappears while passing the video-frame. Then it appears in yellow once again in the center of the field.

**Table 1**. VGA Horizontal Parameters
Parameter         | Lines  | Description
:---------------- | :----: | :------------
Complete Line     | 800    | The total time required to transmit one entire horizontal line (includes everything listed).
Front Porch       | 16     | A short blanking interval after the active image area and before the horizontal sync pulse. No visible pixels are displayed.
Sync Pulse        | 96     | A pulse that tells the monitor that the current horizontal line has ended and the next line is about to begin.
Back Porch        | 48     | A blanking interval after the sync pulse and before the next active image area begins.
Active image area | 640    | The time during which visible pixels are transmitted. This determines the horizontal resolution.

**Table 2**. VGA Vertical Parameters 
Parameter         | Lines  
:---------------- | :----: 
Complete Line     | 525    
Front Porch       | 10     
Sync Pulse        | 2      
Back Porch        | 33     
Active image area | 480    

## Methodology
List of main project files:
- [clock_divider.vhd](https://github.com/scarlettli-04/Simple-Video-Game-Processor-for-VGA/blob/main/project/clock_divider.vhd)
- [vga_sync.vhd](https://github.com/scarlettli-04/Simple-Video-Game-Processor-for-VGA/blob/main/project/vga_sync.vhd)
- [game_logic.vhd](https://github.com/scarlettli-04/Simple-Video-Game-Processor-for-VGA/blob/main/project/game_logic.vhd)
- [frame_gen.vhd](https://github.com/scarlettli-04/Simple-Video-Game-Processor-for-VGA/blob/main/project/frame_gen.vhd)
- [vga_controller.vhd](https://github.com/scarlettli-04/Simple-Video-Game-Processor-for-VGA/blob/main/project/vga_controller.vhd)
- [vga_controller.ucf](https://github.com/scarlettli-04/Simple-Video-Game-Processor-for-VGA/blob/main/project/vga_controller.ucf)

**Figure 1**. Static frame of running Pong game with pixel measurements
![Alt text](diagrams/GameStaticFrame.png)

### Clock divider
Divides the systems specified 50 MHz input clock to 25 MHz. Used to generate the pixel clock frequency in VGA synchronization.  
  
A pixel clock is needed as the FPGA clock is to fast to generate the VGA timing signals, resulting in an incorrect display.

### VGA synchronization 

### Game logic

### Frame generation

## Results
