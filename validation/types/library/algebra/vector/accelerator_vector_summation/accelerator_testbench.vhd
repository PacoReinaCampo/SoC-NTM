--------------------------------------------------------------------------------
--                                            __ _      _     _               --
--                                           / _(_)    | |   | |              --
--                __ _ _   _  ___  ___ _ __ | |_ _  ___| | __| |              --
--               / _` | | | |/ _ \/ _ \ '_ \|  _| |/ _ \ |/ _` |              --
--              | (_| | |_| |  __/  __/ | | | | | |  __/ | (_| |              --
--               \__, |\__,_|\___|\___|_| |_|_| |_|\___|_|\__,_|              --
--                  | |                                                       --
--                  |_|                                                       --
--                                                                            --
--                                                                            --
--              Peripheral-NTM for MPSoC                                      --
--              Neural Turing Machine for MPSoC                               --
--                                                                            --
--------------------------------------------------------------------------------

-- Copyright (c) 2020-2021 by the author(s)
--
-- Permission is hereby granted, free of charge, to any person obtaining a copy
-- of this software and associated documentation files (the "Software"), to deal
-- in the Software without restriction, including without limitation the rights
-- to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
-- copies of the Software, and to permit persons to whom the Software is
-- furnished to do so, subject to the following conditions:
--
-- The above copyright notice and this permission notice shall be included in
-- all copies or substantial portions of the Software.
--
-- THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
-- IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
-- FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
-- AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
-- LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
-- OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
-- THE SOFTWARE.
--
--------------------------------------------------------------------------------
-- Author(s):
--   Paco Reina Campo <pacoreinacampo@queenfield.tech>

library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;
  use std.textio.all;
  use ieee.std_logic_textio.all;

library osvvm;
  use osvvm.RandomBasePkg.all;
  use osvvm.RandomPkg.all;
  use work.accelerator_model_pkg.all;

-- Exercise random number distributions and report their sample counts.

entity accelerator_testbench is
end entity accelerator_testbench;

-- Generate random samples and collect their frequency distribution.

architecture test of accelerator_testbench is

begin

  -- Draw samples and count the occurrences of each result.
  p_random_samples : process

    -- Random generator for the sample distributions.
    variable rv : RandomPType;

    -- Integer sample and its bit representation.
    variable data_int      : integer;
    variable data_slv      : std_logic_vector(3 downto 0);
    variable data_unsigned : unsigned(3 downto 0);
    variable data_signed   : signed(4 downto 0);

    -- Statistics
    -- Test sequence number and histogram storage.
    variable test_num  : integer                      := 0;
    variable results   : integer_array_t(-100 to 100) := (others => 0);
    variable write_buf : line;

  begin

    rv.InitSeed(rv'instance_name); -- Initialize Seed.  Typically done one time

    write(OUTPUT, LF&LF& "Random Range Tests");
    test_init("RandInt(0, 7)  Range 0-7", results, test_num); -- 1

    for i in 1 to 8000 loop -- Target 1000 samples per value

      data_int := rv.RandInt(0, 7);
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    test_init("RandInt(1, 13, (3, 7, 11)  Range 1-13, Exclude 3,7,11", results, test_num); -- 2

    for i in 1 to 10000 loop -- Target 1000 samples per value

      data_int := rv.RandInt(1, 13, (3, 7, 11));
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    test_init("RandSlv(0, 4, 4)  Range 0-4", results, test_num); -- 3

    for i in 1 to 5000 loop -- Target 1000 samples per value

      data_slv := rv.RandSlv(0, 4, 4);
      accumulate_results(to_integer(unsigned(data_slv)), i, results);

    end loop;

    print_results (results);

    test_init("RandUnsigned(4, 9, (0 => 7), 4)  Range 4-9, Exclude 7", results, test_num); -- 4

    for i in 1 to 5000 loop -- Target 1000 samples per value

      data_unsigned := rv.RandUnsigned(4, 9, (0 => 7), 4); -- only 1 exclude element
      accumulate_results(to_integer(data_unsigned), i, results);

    end loop;

    print_results (results);

    test_init("RandSigned(-4, 3, 5)", results, test_num); -- 5

    for i in 1 to 8000 loop -- Target 1000 samples per value

      data_signed := rv.RandSigned(-4, 3, 5);
      accumulate_results(to_integer(data_signed), i, results);

    end loop;

    print_results (results);

    write(OUTPUT, LF&LF& "Random Set Tests");
    test_num := 0;
    test_init("RandInt( (-50, -22, -14, -7, -2, 0, 3, 7, 9, 27, 49, 89, 99)).  Set: (-50, -22, -14, -7, -2, 0, 3, 7, 9, 27, 49, 89, 99)", results, test_num); -- 1

    for i in 1 to 13000 loop -- Target 1000 samples per value

      data_int := rv.RandInt((-50, -22, -14, -7, -2, 0, 3, 7, 9, 27, 49, 89, 99));
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    test_init("RandInt( (-5, -1, 3, 7, 11), (-1, 7) )  Set (-5, -1, 3, 7, 11), Exclude (-1, 7)", results, test_num); -- 2

    for i in 1 to 3000 loop -- Target 1000 samples per value

      data_int := rv.RandInt((-5, -1, 3, 7, 11), (-1, 7));
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    test_init("RandSlv( (1, 2, 3, 7, 11), 4)", results, test_num); -- 3

    for i in 1 to 5000 loop -- Target 1000 samples per value

      data_slv := rv.RandSlv((1, 2, 3, 7, 11), 4);
      accumulate_results(to_integer(unsigned(data_slv)), i, results);

    end loop;

    print_results (results);

    test_init("RandUnsigned( (1, 2, 3, 11), (1 => 3), 4)", results, test_num); -- 4

    for i in 1 to 3000 loop -- Target 1000 samples per value

      data_unsigned := rv.RandUnsigned((1, 2, 3, 11), (1 => 3), 4); -- 1 element middle
      accumulate_results(to_integer(data_unsigned), i, results);

    end loop;

    print_results (results);

    test_init("RandSigned( (-5, -1, 3, 7, 11), 5)", results, test_num); -- 5

    for i in 1 to 5000 loop -- Target 1000 samples per value

      data_signed := rv.RandSigned((-5, -1, 3, 7, 11), 5);
      accumulate_results(to_integer(data_signed), i, results);

    end loop;

    print_results (results);

    write(OUTPUT, LF&LF& "Weighted Distribution Tests");
    test_num := 0;
    -- There is also DistSlv, DistUnsigned, DistSigned
    test_init("RV.DistInt( (7, 2, 1) ) ", results, test_num);

    for i in 1 to 10000 loop -- Loop 1000x per distribute weight

      data_int := rv.DistInt((7, 2, 1));
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    test_init("RV.DistInt( (0, 2, 0, 4, 0, 6, 0, 8, 0, 10), (3,9) );", results, test_num);

    for i in 1 to 16000 loop -- Loop 1000x per distribute weight

      data_int := rv.DistInt((0, 2, 0, 4, 0, 6, 0, 8, 0, 10), (3, 9));
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    write(OUTPUT, LF&LF& "Weighted Distribution with Value");
    test_num := 0;
    -- There is also DistValSlv, DistValUnsigned, DistValSigned
    test_init("RV.DistValInt( ((1, 7), (3, 2), (5, 1)) ) ", results, test_num);

    for i in 1 to 10000 loop -- Loop 1000x per distribute weight

      data_int := rv.DistValInt(((1, 7), (3, 2), (5, 1)));
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    test_init("RV.DistValInt( ((1, 7), (3, 2), (5, 1)), (1=>3) ) Exclude 3", results, test_num);

    for i in 1 to 8000 loop -- Loop 1000x per distribute weight

      data_int := rv.DistValInt(((1, 7), (3, 2), (5, 1)), (1 => 3));
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    write(OUTPUT, LF&LF& "Mode Direct Tests");
    -- There are also real return values
    test_num := 0;
    test_init("Integer Uniform:  Integer Range (0 to 9)", results, test_num);

    for i in 1 to 10000 loop -- Target 1000 samples per value

      data_int := rv.uniform(0, 9);
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    test_init("Integer FavorSmall:  Integer Range (0 to 9)", results, test_num);

    for i in 1 to 10000 loop -- Target 1000 samples per value

      data_int := rv.FavorSmall(0, 9);
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    test_init("Integer FavorBig:  Integer Range (0 to 9)", results, test_num);

    for i in 1 to 10000 loop -- Target 1000 samples per value

      data_int := rv.FavorBig(0, 9);
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    test_init("Integer NORMAL, 50.0, 5.0 range -100 to 100", results, test_num);

    for i in 1 to 100000 loop -- Target 1000 samples per value

      data_int := rv.Normal(50.0, 5.0, -100, 100);
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    test_init("Integer Poisson, 10.0, -100, 100", results, test_num);

    for i in 1 to 10000 loop -- Target 1000 samples per value

      data_int := rv.Poisson(10.0, -100, 100);
      accumulate_results(data_int, i, results);

    end loop;

    print_results (results);

    wait;

  end process p_random_samples;

end architecture test;
