-- test.adb -- sample Ada source for exercising PFXADA.
-- Written by Claude (Opus 5), 26 Dec 2026, for Seymour J. Metz (Shmuel).
--
-- The lines below give the macro the contexts its look-back has to tell
-- apart: a declaration, a statement inside a block, a line continued
-- because it has no ";" yet, a line comment, a blank line, a labelled
-- loop, and a line that starts with END.  Type a prefix command on any
-- of them: IF, LOOP, FOR, WHILE, CASE, WHEN, OT, DEC, BEG, EXC, PROC,
-- FU, PACK, REC, TAS, PROT, ENT, ACC, SEL, EXI, RET.

with Ada.Text_IO;
with Ada.Strings.Fixed;

package body Demo is

   Limit : constant Natural := 10;

   procedure Report (Item  : in String;
                     Count : in Natural) is
      Prefix : constant String := "demo: ";
   begin
      -- a statement, for a prefix command on a line inside a block
      Ada.Text_IO.Put_Line (Prefix & Item);

      if Count > Limit then
         Ada.Text_IO.Put_Line ("over the limit");
      else
         Ada.Text_IO.Put_Line ("within the limit");
      end if;

      <<Again>>
      loop
         exit when Count = 0;
      end loop;

      case Count is
         when 0 =>
            null;
         when others =>
            Ada.Text_IO.Put_Line ("counted");
      end case;
   end Report;

end Demo;
