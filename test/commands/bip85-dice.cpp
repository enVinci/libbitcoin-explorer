/**
 * Copyright (c) 2011-2023 libbitcoin developers (see AUTHORS)
 *
 * This file is part of libbitcoin.
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * You should have received a copy of the GNU Affero General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */
#include "command.hpp"

BX_USING_NAMESPACES()

BOOST_AUTO_TEST_SUITE(offline)
BOOST_AUTO_TEST_SUITE(bip85_dice__invoke)

// BIP85 test vectors.
#define BIP85_ROOT "xprv9s21ZrQH143K2LBWUUQRFXhucrQqBpKdRRxNVq2zBqsx8HVqFk2uYo8kmbaLLHRdqtQpUm98uKfu3vca1LqdGhUtyoFnCNkfmXRyPXLjbKb"

BOOST_AUTO_TEST_CASE(bip85_dice__invoke__6_sides_10_rolls__okay_output)
{
    BX_DECLARE_COMMAND(bip85_dice);
    command.set_sides_option(6);
    command.set_rolls_option(10);
    command.set_index_option(0);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("1,0,0,2,0,1,5,5,2,4\n");
}

BOOST_AUTO_TEST_CASE(bip85_dice__invoke__1000_sides_6_rolls__okay_output)
{
    BX_DECLARE_COMMAND(bip85_dice);
    command.set_sides_option(1000);
    command.set_rolls_option(6);
    command.set_index_option(0);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("91,891,635,172,531,129\n");
}

BOOST_AUTO_TEST_CASE(bip85_dice__invoke__1_side__invalid_sides)
{
    BX_DECLARE_COMMAND(bip85_dice);
    command.set_sides_option(1);
    command.set_rolls_option(10);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_DICE_INVALID_SIDES "\n");
}

BOOST_AUTO_TEST_CASE(bip85_dice__invoke__hardened_sides__invalid_sides)
{
    BX_DECLARE_COMMAND(bip85_dice);
    command.set_sides_option(2147483648u);
    command.set_rolls_option(10);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_DICE_INVALID_SIDES "\n");
}

BOOST_AUTO_TEST_CASE(bip85_dice__invoke__0_rolls__invalid_rolls)
{
    BX_DECLARE_COMMAND(bip85_dice);
    command.set_sides_option(6);
    command.set_rolls_option(0);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_DICE_INVALID_ROLLS "\n");
}

BOOST_AUTO_TEST_CASE(bip85_dice__invoke__hardened_index__invalid_index)
{
    BX_DECLARE_COMMAND(bip85_dice);
    command.set_sides_option(6);
    command.set_rolls_option(10);
    command.set_index_option(2147483648u);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_DICE_INVALID_INDEX "\n");
}

BOOST_AUTO_TEST_SUITE_END()
BOOST_AUTO_TEST_SUITE_END()
