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
#ifndef BX_BIP85_DICE_HPP
#define BX_BIP85_DICE_HPP

#include <cstdint>
#include <iostream>
#include <string>
#include <vector>
#include <boost/program_options.hpp>
#include <bitcoin/system.hpp>
#include <bitcoin/explorer/command.hpp>
#include <bitcoin/explorer/define.hpp>
#include <bitcoin/explorer/generated.hpp>
#include <bitcoin/explorer/config/address.hpp>
#include <bitcoin/explorer/config/algorithm.hpp>
#include <bitcoin/explorer/config/btc.hpp>
#include <bitcoin/explorer/config/byte.hpp>
#include <bitcoin/explorer/config/cert_key.hpp>
#include <bitcoin/explorer/config/dictionary.hpp>
#include <bitcoin/explorer/config/ec_private.hpp>
#include <bitcoin/explorer/config/electrum.hpp>
#include <bitcoin/explorer/config/encoding.hpp>
#include <bitcoin/explorer/config/endorsement.hpp>
#include <bitcoin/explorer/config/hashtype.hpp>
#include <bitcoin/explorer/config/hd_key.hpp>
#include <bitcoin/explorer/config/header.hpp>
#include <bitcoin/explorer/config/input.hpp>
#include <bitcoin/explorer/config/language.hpp>
#include <bitcoin/explorer/config/output.hpp>
#include <bitcoin/explorer/config/raw.hpp>
#include <bitcoin/explorer/config/script.hpp>
#include <bitcoin/explorer/config/signature.hpp>
#include <bitcoin/explorer/config/transaction.hpp>
#include <bitcoin/explorer/config/wrapper.hpp>
#include <bitcoin/explorer/utility.hpp>

/********* GENERATED SOURCE CODE, DO NOT EDIT EXCEPT EXPERIMENTALLY **********/

namespace libbitcoin {
namespace explorer {
namespace commands {

/**
 * Various localizable strings.
 */
#define BX_BIP85_DICE_INVALID_SIDES \
    "The number of sides must be from 2 to 2147483647."
#define BX_BIP85_DICE_INVALID_ROLLS \
    "The number of rolls must be from 1 to 2147483647."
#define BX_BIP85_DICE_INVALID_INDEX \
    "The index must be less than 2147483648."
#define BX_BIP85_DICE_INVALID_KEY \
    "The key is not an xprv or tprv private key, or the derivation produced an invalid key."

/**
 * Class to implement the bip85-dice command.
 */
class BCX_API bip85_dice
  : public command
{
public:

    /**
     * The symbolic (not localizable) command name, lower case.
     */
    static const char* symbol()
    {
        return "bip85-dice";
    }


    /**
     * Destructor.
     */
    virtual ~bip85_dice()
    {
    }

    /**
     * The member symbolic (not localizable) command name, lower case.
     */
    virtual const char* name()
    {
        return bip85_dice::symbol();
    }

    /**
     * The localizable command category name, upper case.
     */
    virtual const char* category()
    {
        return "WALLET";
    }

    /**
     * The localizable command description.
     */
    virtual const char* description()
    {
        return "Derive deterministic dice rolls (BIP85 application 89101) from a HD (BIP32) private key. Rolls are zero-indexed and comma separated.";
    }

    /**
     * Load program argument definitions.
     * A value of -1 indicates that the number of instances is unlimited.
     * @return  The loaded program argument definitions.
     */
    virtual arguments_metadata& load_arguments()
    {
        return get_argument_metadata()
            .add("HD_PRIVATE_KEY", 1);
    }

	/**
     * Load parameter fallbacks from file or input as appropriate.
     * @param[in]  input  The input stream for loading the parameters.
     * @param[in]         The loaded variables.
     */
    virtual void load_fallbacks(std::istream& input,
        po::variables_map& variables)
    {
        const auto raw = requires_raw_input();
        load_input(get_hd_private_key_argument(), "HD_PRIVATE_KEY", variables, input, raw);
    }

    /**
     * Load program option definitions.
     * BUGBUG: see boost bug/fix: svn.boost.org/trac/boost/ticket/8009
     * @return  The loaded program option definitions.
     */
    virtual options_metadata& load_options()
    {
        using namespace po;
        options_description& options = get_option_metadata();
        options.add_options()
        (
            BX_HELP_VARIABLE ",h",
            value<bool>()->zero_tokens(),
            "Get a description and instructions for this command."
        )
        (
            BX_CONFIG_VARIABLE ",c",
            value<boost::filesystem::path>(),
            "The path to the configuration settings file."
        )
        (
            "sides,s",
            value<uint32_t>(&option_.sides)->default_value(6),
            "The number of sides of the die, from 2 to 2147483647, defaults to 6."
        )
        (
            "rolls,r",
            value<uint32_t>(&option_.rolls)->default_value(10),
            "The number of rolls, from 1 to 2147483647, defaults to 10."
        )
        (
            "index,i",
            value<uint32_t>(&option_.index),
            "The BIP85 index, defaults to 0."
        )
        (
            "HD_PRIVATE_KEY",
            value<bc::wallet::hd_private>(&argument_.hd_private_key),
            "The HD root private key. If not specified the key is read from STDIN."
        );

        return options;
    }

    /**
     * Set variable defaults from configuration variable values.
     * @param[in]  variables  The loaded variables.
     */
    virtual void set_defaults_from_config(po::variables_map& variables)
    {
    }

    /**
     * Invoke the command.
     * @param[out]  output  The input stream for the command execution.
     * @param[out]  error   The input stream for the command execution.
     * @return              The appropriate console return code { -1, 0, 1 }.
     */
    virtual console_result invoke(std::ostream& output,
        std::ostream& cerr);

    /* Properties */

    /**
     * Get the value of the HD_PRIVATE_KEY argument.
     */
    virtual bc::wallet::hd_private& get_hd_private_key_argument()
    {
        return argument_.hd_private_key;
    }

    /**
     * Set the value of the HD_PRIVATE_KEY argument.
     */
    virtual void set_hd_private_key_argument(
        const bc::wallet::hd_private& value)
    {
        argument_.hd_private_key = value;
    }

    /**
     * Get the value of the sides option.
     */
    virtual uint32_t& get_sides_option()
    {
        return option_.sides;
    }

    /**
     * Set the value of the sides option.
     */
    virtual void set_sides_option(
        const uint32_t& value)
    {
        option_.sides = value;
    }

    /**
     * Get the value of the rolls option.
     */
    virtual uint32_t& get_rolls_option()
    {
        return option_.rolls;
    }

    /**
     * Set the value of the rolls option.
     */
    virtual void set_rolls_option(
        const uint32_t& value)
    {
        option_.rolls = value;
    }

    /**
     * Get the value of the index option.
     */
    virtual uint32_t& get_index_option()
    {
        return option_.index;
    }

    /**
     * Set the value of the index option.
     */
    virtual void set_index_option(
        const uint32_t& value)
    {
        option_.index = value;
    }

private:

    /**
     * Command line argument bound variables.
     * Uses cross-compiler safe constructor-based zeroize.
     * Zeroize for unit test consistency with program_options initialization.
     */
    struct argument
    {
        argument()
          : hd_private_key()
        {
        }

        bc::wallet::hd_private hd_private_key;
    } argument_;

    /**
     * Command line option bound variables.
     * Uses cross-compiler safe constructor-based zeroize.
     * Zeroize for unit test consistency with program_options initialization.
     */
    struct option
    {
        option()
          : sides(),
            rolls(),
            index()
        {
        }

        uint32_t sides;
        uint32_t rolls;
        uint32_t index;
    } option_;
};

} // namespace commands
} // namespace explorer
} // namespace libbitcoin

#endif
