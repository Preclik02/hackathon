PuckBot - final package
=======================
Rope robot (rope 3 mm) that holds 4 PLA pucks (19.5 mm x 10 mm), drops them with a servo gate,
and carries a ball holder arm on the front. Third place at the hackathon (3rd of 8).

stl_to_print/   13 printable parts (all watertight). Print the gate with the recess side up,
                the wheels flat (flange on the bed), the ball arm flat, arm_drop on its side.
openscad/       puckbot.scad = master parametric model (set `part` to choose a part);
                parts/ = one standalone .scad per part.
wiring/         wiring_v6 = ESP32 version (batteries -> L298N 5 V rail). The final robot used a
                Raspberry Pi Pico WH instead, with its own re-made wiring and code (not in this zip).
code/           PuckBot.ino (first ESP32 version), PuckBot_v2.ino (ESP32, safer start-up).
pictures/       full build renders, side view (arm bottom = 12 cm under the rope), parts sheet, gate close-up.

Hardware: M3 x 26 mm bolt + nut at every joint; 50 mm inner-diameter O-rings (4.5 mm thick) as wheel tyres;
28BYJ-48 + ULN2003; SG90 servo; 2 x 18650 (7.4-8.4 V) with an L298N board used as a 5 V regulator.

Key settings in puckbot.scad: arm_drop (120 = bottom of the arm 12 cm below the rope), arm_t (ball arm thickness 5),
strut_t / dshelf_t (drop bracket 5 / 6 mm), horn_clr (gate recess play 0.5), key_h (holder handle thickness, assumed 6),
slot_depth (holder slot depth, assumed 14), horn_gap (servo horn height, assumed 3.5). Measure these on the real parts.

#### ^^ CLAUDE GENERATED ^^

# Yapping
So, as claude described the dimensions and where what file is, you might see we (or just I) have used claude a lot through out the 24 hours. I have thought about the general idea as always measured everything with precision but I gave it to do the wiring part schema, and 3d modeling.
I had to do all of the physical work myslef of course, such as wiring by the scheme, getting the prints to print well and uploading the code. I have however not used it all the time. I have also done a lot of stuff by myself (e.g. we got really unlucky since the hackathon was kinda not prepared because of slow delivery from not named companies, we got broken battery pack which should give us 8V output on + and - wires which it did not. So I had to come up with solution where I soldered new connection to the battery pack so it gives the 8V now). I generally had to improvise a lot through out this project.
We had issues with the 8V even than, because we routed it through l289n for it to get us clean 5V output which we got to a rail on breadboard where it was taken to esp32, servo, 28BYJ-48 stepper motor (by the uln2003 of course). With this rail not giving the esp32 the right stable power for it to host wifi connection. Which I fixed switching the whole thing to raspberry pico WH in the last 4 hours we had left. I got this idea from a random guy that approched me when he was checking out other teams. He said they have been using the rpi for the whole time and it works well so I tried it too and it worked first try, we just had to re-make the code a bit but the wiring was the same. I have than learned that I didn't had to connect the uln2003 to rpi directly using the 5V and shit I could have used the l289n and its input and output pins which I was told to keep out of this, which I did because I did not know what l289n was.

# Tasks
When we got to the event, we were told the tasks our robot should be doing. There were going to be 3 disciplines or tasks.
**1st** - The robot should be able to hold onto a rope 3 meters in the air, drive autonomously or with wireless connection, and drop pucks in boxes, the boxes were rated by what hole they had. The smaller the hole the more points you got. The full team had to start tihis discipline 3 meters from the rope, one will drive 2 will get the robot up the rope and one will be navigating the guy driving where to drop the pucks. No one from the team had the right to be next to the robot or be touching it, everyone had to be at least 1 meter away from it. All of this and taking the robot back from the rope down had to be done in 3 minutes time. The boxes went like this 20-40-80-400.

We finished this task 2nd even though not officially announced. We got the robot on by force opening small hole in between the servo wheel and the holder (with the 2nd wheel taken off) and screwing the other wheel on while it was on. Than the navigator got the pucks spot on and we got all of our pucks in 80 point box, which made us 2nd. The 1st team from this task got all of them into the 400 box which is huge respect to them, droping 4 pucks into almost the same size hole as pucks from 3 meter distance is crazy in my opinion.

**2nd** - The robot should have a fill for hole which holds a ball. The ball construction which sticks onto the fill had to be 12 cm under the rope and not guarded by anything. The robot should preferably have also a weapon which should get the other teams ball off before they do it to us. The challange was that the robots will go against each other on 1 rope and whichevers ball drops first looses.

We got our robot to hold the ball just about the 12cm under the rope, we had no weapon because we had not printing time left. We almost haven't finished even the ball holder. We screwed the arm into the robot while the organization was talking about what will be happening now when the 24h time was finished. In the actual chalange we got against us a team that was not even moving on the rope, and also had no weapon. The organization told us that travelling to the oponent was more than not doing anything so we won it like this, and moved onto the last discipline.

**3rd** - The robot should have a hold on its back or in front this doesn't really matter where it should be hooked onto another rope while holding onto a rope. This was test of the robots torque and test about that if we had gears. Whichever team dragged the other teams robot fruther wins.

We didn't have any hold for the hook, so I improvised at the last few hours. I got a broken holder for the pucks which looks like rfid chip and soldered a hole into it, (yes with soldered) than I also soldered it onto the body. I soldered it because we didn't have any fire or screws to waste. I soldered it onto the body just like you would do weld it together. Since PLA on PLA sticks when heated it worked pretty well and didn't snapped of the 2nd the motors went off. But since we used 28BYJ-48 and we had no gears, and the robot is generally pretty light. We lost this big. We got dragged in like 5 second at most. Sadly this would have been won by us maybe if we used the right input and output pins from l289n to uln2003 and we got the robot heavier. So we lost at 3rd place like this, even though it was not announced like it. With this we didn't make to the finale sadly.

The finale was in the 2nd discipline again, which we would have not stood a chance in. Prize I won was 1 month of claude pro from a friend from our team, since he made a bet if we finish top 3 he will wire me 500 czk which covers the claude pro.


# My feelings
What I think about this is that like because I am freshman at high school, and competing with anyone from the highschool. This was pretty good performence. I am also pretty introvertive and performing the disciplines for the 1st time ever where 200+ people were watching me do it was pretty insane for me. Competing with 7 teams of 4 people when I was the only one building thinking and wiring from our team is also pretty crazy for my brain. I will most likely need some reality check after this because my ego is skyrocketing in the air after this. I just need to be calm about this but like now after the whole thing I feel like I am going crazy, and I am still locked in for some reason.
I also made my connection with the friends from high school much bigger because they now know the larp is not really larp, but a lot of hands on experience. Also now after this event I found myself loving drum and bass because it kept me on feet after 36 hours of deep work.


