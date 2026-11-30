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
BOOST_AUTO_TEST_SUITE(bip85_mnemonic__invoke)

// BIP85 test vectors.
#define BIP85_ROOT "xprv9s21ZrQH143K2LBWUUQRFXhucrQqBpKdRRxNVq2zBqsx8HVqFk2uYo8kmbaLLHRdqtQpUm98uKfu3vca1LqdGhUtyoFnCNkfmXRyPXLjbKb"

BOOST_AUTO_TEST_CASE(bip85_mnemonic__invoke__en_12__okay_output)
{
    BX_DECLARE_COMMAND(bip85_mnemonic);
    command.set_language_option({ "en" });
    command.set_words_option(12);
    command.set_index_option(0);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("girl mad pet galaxy egg matter matrix prison refuse sense ordinary nose\n");
}

BOOST_AUTO_TEST_CASE(bip85_mnemonic__invoke__en_18__okay_output)
{
    BX_DECLARE_COMMAND(bip85_mnemonic);
    command.set_language_option({ "en" });
    command.set_words_option(18);
    command.set_index_option(0);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("near account window bike charge season chef number sketch tomorrow excuse sniff circle vital hockey outdoor supply token\n");
}

BOOST_AUTO_TEST_CASE(bip85_mnemonic__invoke__en_24__okay_output)
{
    BX_DECLARE_COMMAND(bip85_mnemonic);
    command.set_language_option({ "en" });
    command.set_words_option(24);
    command.set_index_option(0);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("puppy ocean match cereal symbol another shed magic wrap hammer bulb intact gadget divorce twin tonight reason outdoor destroy simple truth cigar social volcano\n");
}

BOOST_AUTO_TEST_CASE(bip85_mnemonic__invoke__es_24_index_3__okay_output)
{
    BX_DECLARE_COMMAND(bip85_mnemonic);
    command.set_language_option({ "es" });
    command.set_words_option(24);
    command.set_index_option(3);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("aseo sol diario modelo mezcla envío balcón verano talento broca árbol profesor aula amasar necio perder élite enredo llave superar elixir siete ochenta yogur\n");
}

BOOST_AUTO_TEST_CASE(bip85_mnemonic__invoke__13_words__invalid_words)
{
    BX_DECLARE_COMMAND(bip85_mnemonic);
    command.set_words_option(13);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_MNEMONIC_INVALID_WORDS "\n");
}

BOOST_AUTO_TEST_CASE(bip85_mnemonic__invoke__27_words__invalid_words)
{
    BX_DECLARE_COMMAND(bip85_mnemonic);
    command.set_words_option(27);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_MNEMONIC_INVALID_WORDS "\n");
}

BOOST_AUTO_TEST_CASE(bip85_mnemonic__invoke__hardened_index__invalid_index)
{
    BX_DECLARE_COMMAND(bip85_mnemonic);
    command.set_words_option(12);
    command.set_index_option(2147483648u);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_MNEMONIC_INVALID_INDEX "\n");
}

BOOST_AUTO_TEST_SUITE_END()
BOOST_AUTO_TEST_SUITE_END()
