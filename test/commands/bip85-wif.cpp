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
BOOST_AUTO_TEST_SUITE(bip85_wif__invoke)

// BIP85 test vectors.
#define BIP85_ROOT "xprv9s21ZrQH143K2LBWUUQRFXhucrQqBpKdRRxNVq2zBqsx8HVqFk2uYo8kmbaLLHRdqtQpUm98uKfu3vca1LqdGhUtyoFnCNkfmXRyPXLjbKb"
#define BIP85_TESTNET_ROOT "tprv8ZgxMBicQKsPd9R393FvRBKtvyq3RLMdkysVNFTSfpNRutEvF7Nf4YWCgmjzLeoxDKwbUrku4gFhWnAK8ZBa5kkVWSU5rjUigdBPqEuq5Ah"

BOOST_AUTO_TEST_CASE(bip85_wif__invoke__index_0__okay_output)
{
    BX_DECLARE_COMMAND(bip85_wif);
    command.set_index_option(0);
    command.set_version_option(128);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("Kzyv4uF39d4Jrw2W7UryTHwZr1zQVNk4dAFyqE6BuMrMh1Za7uhp\n");
}

BOOST_AUTO_TEST_CASE(bip85_wif__invoke__index_1__okay_output)
{
    BX_DECLARE_COMMAND(bip85_wif);
    command.set_index_option(1);
    command.set_version_option(128);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("L45nghBsnmqaGj9Vy64FCw9AyJNi6K4LUFP4r41tYHmQLEyXUkYP\n");
}

BOOST_AUTO_TEST_CASE(bip85_wif__invoke__testnet__okay_output)
{
    BX_DECLARE_COMMAND(bip85_wif);
    command.set_index_option(0);
    command.set_version_option(239);
    command.set_hd_private_key_argument({ BIP85_TESTNET_ROOT, bc::wallet::hd_private::testnet });
    BX_REQUIRE_OKAY(command.invoke(output, error));
    BX_REQUIRE_OUTPUT("cRLuXpEtagka2NVmVtg6pcSdUFHp9pqkhCQSweYhQUWMwkdaaVsk\n");
}

BOOST_AUTO_TEST_CASE(bip85_wif__invoke__hardened_index__invalid_index)
{
    BX_DECLARE_COMMAND(bip85_wif);
    command.set_index_option(2147483648u);
    command.set_version_option(128);
    command.set_hd_private_key_argument({ BIP85_ROOT });
    BX_REQUIRE_FAILURE(command.invoke(output, error));
    BX_REQUIRE_ERROR(BX_BIP85_WIF_INVALID_INDEX "\n");
}

BOOST_AUTO_TEST_SUITE_END()
BOOST_AUTO_TEST_SUITE_END()
