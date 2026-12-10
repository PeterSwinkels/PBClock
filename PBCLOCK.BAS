$CPU 8086
$DIM ALL
$ERROR ALL ON
$EVENT ON
$FLOAT NPX
$OPTION CNTLBREAK OFF
$OPTION GOSUB OFF
$OPTIMIZE SPEED
$SOUND 1
$STACK 2048
$STRING 32
DEFINT A-Z

DECLARE FUNCTION CurrentTime (Advance AS INTEGER, NewHour AS INTEGER, NewMinute AS INTEGER, NewSecond AS INTEGER) AS DOUBLE
DECLARE FUNCTION GetHours (Seconds AS DOUBLE) AS INTEGER
DECLARE FUNCTION GetMinutes (Seconds AS DOUBLE) AS INTEGER
DECLARE FUNCTION GetSeconds (Seconds AS DOUBLE) AS INTEGER
DECLARE SUB DrawClock (DisplayedTime AS DOUBLE)
DECLARE SUB Initialize ()
DECLARE SUB Main ()
DECLARE SUB Quit ()

%FALSE = 0
%NONE = -1
%TRUE = -1

%BACKGROUND = 0
%CLOCKSIZE = 190
%HANDNUTSIZE = 3
%HOURSTODEGREES = 30
%LARGEMARKINTERVAL = 3
%MINUTESTODEGREES = 6
%SECONDSPERHOUR = 3600
%SECONDSPERMINUTE = 60
%SECONDSTODEGREES = 6
%TWELVEHOURANGLE = -90

DIM DEGREESPERRADIAN AS SHARED DOUBLE
DIM MINUTESTOFRACTION AS SHARED DOUBLE
DIM PI AS SHARED DOUBLE

ON TIMER(1) GOSUB ClockTick
Initialize
CALL Main
Quit
END

ClockTick:
DrawClock CurrentTime(%TRUE, %NONE, %NONE, %NONE)
RETURN

FUNCTION CurrentTime (Advance AS INTEGER, NewHour AS INTEGER, NewMinute AS INTEGER, NewSecond AS INTEGER) AS DOUBLE
DIM Seconds AS DOUBLE
STATIC Seconds

   IF Advance THEN
      IF GetSeconds(Seconds) = 59 THEN
         Seconds = (GetHours(Seconds) * CLNG(%SECONDSPERHOUR)) + (GetMinutes(Seconds) * %SECONDSPERMINUTE)
         IF GetMinutes(Seconds) = 59 THEN
            Seconds = GetHours(Seconds) * %SECONDSPERHOUR
            IF GetHours(Seconds) = 23 THEN
               Seconds = 0
            ELSE
               Seconds = Seconds + %SECONDSPERHOUR
            END IF
         ELSE
            Seconds = Seconds + %SECONDSPERMINUTE
         END IF
      ELSE
         INCR Seconds
      END IF
   ELSE
      IF NOT NewHour = %NONE THEN
         Seconds = GetSeconds(Seconds) + (GetMinutes(Seconds) * %SECONDSPERMINUTE) + (NewHour * CLNG(%SECONDSPERHOUR))
      END IF
      IF NOT NewMinute = %NONE THEN
         Seconds = GetSeconds(Seconds) + (NewMinute * %SECONDSPERMINUTE) + (GetHours(Seconds) * CLNG(%SECONDSPERHOUR))
      END IF
      IF NOT NewSecond = %NONE THEN
         Seconds = NewSecond + (GetMinutes(Seconds) * %SECONDSPERMINUTE) + (GetHours(Seconds) * CLNG(%SECONDSPERHOUR))
      END IF
   END IF

   CurrentTime = Seconds
END FUNCTION

SUB DrawClock (DisplayedTime AS DOUBLE)
DIM ClockX AS INTEGER
DIM ClockY AS INTEGER
DIM HourAsRadians AS DOUBLE
DIM HourHandLength AS INTEGER
DIM HourHandX AS INTEGER
DIM HourHandY AS INTEGER
DIM HourOnFace AS INTEGER
DIM LargeMarkLength AS INTEGER
DIM MarkLength AS INTEGER
DIM MinuteAsRadians AS DOUBLE
DIM MinuteHandLength AS INTEGER
DIM MinuteHandX AS INTEGER
DIM MinuteHandY AS INTEGER
DIM SecondHandX AS INTEGER
DIM SecondHandY AS INTEGER
DIM SecondHandLength AS INTEGER
DIM SecondAsRadians AS DOUBLE
DIM SmallMarkLength AS INTEGER

STATIC HourHandX
STATIC HourHandY
STATIC MinuteHandX
STATIC MinuteHandY
STATIC SecondHandX
STATIC SecondHandY

   HourHandLength = %CLOCKSIZE / 1.6
   LargeMarkLength = HourHandLength / 2.5
   MinuteHandLength = HourHandLength * 1.5
   SecondHandLength = HourHandLength * 1.5
   SmallMarkLength = LargeMarkLength / 2

   ClockX = %CLOCKSIZE * 1.5
   ClockY = %CLOCKSIZE * 1.1

   LINE (ClockX, ClockY)-(HourHandX, HourHandY), %BACKGROUND
   LINE (ClockX, ClockY)-(MinuteHandX, MinuteHandY), %BACKGROUND
   LINE (ClockX, ClockY)-(SecondHandX, SecondHandY), %BACKGROUND

   FOR HourOnFace = 0 TO 11
      HourAsRadians = ((HourOnFace * %HOURSTODEGREES) + %TWELVEHOURANGLE) / DegreesPerRadian
      IF HourOnFace MOD %LARGEMARKINTERVAL = 0 THEN MarkLength = LargeMarkLength ELSE MarkLength = SmallMarkLength
      LINE ((COS(HourAsRadians) * %CLOCKSIZE) + ClockX, (SIN(HourAsRadians) * %CLOCKSIZE) + ClockY)-((COS(HourAsRadians) * (%CLOCKSIZE - MarkLength)) + ClockX, (SIN(HourAsRadians) * (%CLOCKSIZE - MarkLength)) + ClockY), 14
   NEXT HourOnFace
   CIRCLE (ClockX, ClockY), %CLOCKSIZE, 1

   HourAsRadians = (((GetHours(DisplayedTime) + GetMinutes(DisplayedTime) * MinutesToFraction#) * %HOURSTODEGREES) + %TWELVEHOURANGLE) / DegreesPerRadian
   SecondAsRadians = ((GetSeconds(DisplayedTime) * %SECONDSTODEGREES) + %TWELVEHOURANGLE) / DegreesPerRadian
   MinuteAsRadians = ((GetMinutes(DisplayedTime) * %MINUTESTODEGREES) + %TWELVEHOURANGLE) / DegreesPerRadian

   HourHandX = (COS(HourAsRadians) * HourHandLength) + ClockX
   HourHandY = (SIN(HourAsRadians) * HourHandLength) + ClockY
   MinuteHandX = (COS(MinuteAsRadians) * MinuteHandLength) + ClockX
   MinuteHandY = (SIN(MinuteAsRadians) * MinuteHandLength) + ClockY
   SecondHandX = (COS(SecondAsRadians) * SecondHandLength) + ClockX
   SecondHandY = (SIN(SecondAsRadians) * SecondHandLength) + ClockY

   LINE (ClockX, ClockY)-(HourHandX, HourHandY), 2
   LINE (ClockX, ClockY)-(MinuteHandX, MinuteHandY), 2
   LINE (ClockX, ClockY)-(SecondHandX, SecondHandY), 4
   CIRCLE (ClockX, ClockY), %HANDNUTSIZE, 15
END SUB

FUNCTION GetHours (Seconds AS DOUBLE) AS INTEGER
   GetHours = INT(Seconds / %SECONDSPERHOUR)
END FUNCTION

FUNCTION GetMinutes (Seconds AS DOUBLE) AS INTEGER
   GetMinutes = INT((Seconds - (GetHours(Seconds) * CDBL(%SECONDSPERHOUR))) / %SECONDSPERMINUTE)
END FUNCTION

FUNCTION GetSeconds (Seconds AS DOUBLE) AS INTEGER
   GetSeconds = INT(Seconds - (GetHours(Seconds) * CDBL(%SECONDSPERHOUR)) - (GetMinutes(Seconds) * CDBL(%SECONDSPERMINUTE)))
END FUNCTION

SUB Initialize ()
   MinutesToFraction = 1 / 60
   PI = 3.14159265358979#
   DegreesPerRadian = 180 / PI

   SCREEN 12
   WIDTH 80, 30
   CLS
   COLOR 3
   TIMER ON
END SUB

SUB Main ()
DIM KeyCode AS STRING
DIM Seconds AS DOUBLE

   Seconds = CurrentTime(%FALSE, GetHours(TIMER), GetMinutes(TIMER), GetSeconds(TIMER))
   DrawClock CurrentTime(%FALSE, %NONE, %NONE, %NONE)

   LOCATE (%CLOCKSIZE / 8) + 3, 1
   PRINT "   PBClock v1.01 - by: Peter Swinkels, ***2025***"
   PRINT "   Press the a or A keys to quickly advance the time. Escape = quit"

   DO
      DO
         KeyCode = INKEY$
      LOOP WHILE KeyCode = ""
      SELECT CASE KeyCode
         CASE "a", "A"
            Seconds = CurrentTime(%FALSE, %NONE, %NONE, %NONE)
            IF KeyCode$ = "A" THEN
               IF GetHours(Seconds) = 23 THEN Seconds = 0 ELSE Seconds = Seconds + %SECONDSPERHOUR
            ELSE
               IF GetMinutes(Seconds) = 59 THEN
                  Seconds = GetHours(Seconds) * CLNG(%SECONDSPERHOUR)
                  IF GetHours(Seconds) = 23 THEN Seconds = 0 ELSE Seconds = Seconds + %SECONDSPERHOUR
               ELSE
                  Seconds = Seconds + %SECONDSPERMINUTE
               END IF
            END IF
            DrawClock CurrentTime(%FALSE, GetHours(Seconds), GetMinutes(Seconds), %NONE)
         CASE CHR$(27)
            EXIT DO
      END SELECT
   LOOP
END SUB

SUB Quit ()
   TIMER OFF
   SCREEN 0
   WIDTH 80, 25
   COLOR 7, 0
   CLS
   SYSTEM
END SUB

