# Simple Video Game Processor for VGA
Simple Video Game Processor for VGA project using Xilinx ISE CAD system and hardware evaluation platform based on Xilinx Spartan-3E FPGA.

## Project Specifications
The Simple Video-Game Processor (SVGP) should provide:
1. Static video-frame – game field in green color with white borders.
2. Dynamic elements:  
   i) yellow “ball” which can “fly” on the field between the borders reflecting from borders and from players  
   ii) players in “blue” and “ping” colors which can move up and down being controlled by switches on the board accordingly.
3. Behavior:  
   i) when ball hits the boarder or “player” it changes its trajectory as of +90 angular degrees according to the direction of hit (e.g. from down to up when hitting the bottom border, etc.).  
   ii) when ball pass the “gate” on left or right hand side it changes it color to red and disappears while passing the video-frame. Then it appears in yellow once again in the center of the field.

**Table 1**. VGA Horizontal Parameters
Parameter         | Lines  | Description
:---------------- | :----: | :------------
Complete Line     | 800    |
Front Porch       | 16     |
Sync Pulse        | 96     |
Back Porch        | 48     |
Active image area | 640    |

**Table 2**. VGA Vertical Parameters 
Parameter         | Lines  | Description
:---------------- | :----: | :------------
Complete Line     | 525    |
Front Porch       | 10     |
Sync Pulse        | 2      |
Back Porch        | 33     |
Active image area | 480    |

## Methodology
List of main project files:
- [clock_divider.vhd](https://github.com/scarlettli-04/Simple-Video-Game-Processor-for-VGA/blob/main/project2/clock_divider.vhd)
- [vga_sync.vhd](https://github.com/scarlettli-04/Simple-Video-Game-Processor-for-VGA/blob/main/project2/vga_sync.vhd)
- [game_logic.vhd](https://github.com/scarlettli-04/Simple-Video-Game-Processor-for-VGA/blob/main/project2/game_logic.vhd)
- [frame_gen.vhd](https://github.com/scarlettli-04/Simple-Video-Game-Processor-for-VGA/blob/main/project2/frame_gen.vhd)
- [vga_controller.vhd](https://github.com/scarlettli-04/Simple-Video-Game-Processor-for-VGA/blob/main/project2/vga_controller.vhd)
- [vga_controller.ucf](https://github.com/scarlettli-04/Simple-Video-Game-Processor-for-VGA/blob/main/project2/vga_controller.ucf)

### Clock divider

### VGA synchronization 

### Game logic

### Frame generation

## Results
