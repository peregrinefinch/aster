% SPDX-License-Identifier: Apache-2.0

-module(aster_ffi).

-export([value/1, atom/1, characters/1, bit_literal/2, tuple/1, literal/1, encode/1, render/1, compile/1]).

%% Decode only at an output boundary. Builder calls do not intern names.
value(Value) -> Value.
atom(Name) -> {aster_atom, Name}.
characters(Text) -> unicode:characters_to_list(Text).
bit_literal(Line, Bytes) -> {aster_bit_literal, Line, Bytes}.
tuple(Elements) -> {aster_tuple, Elements}.

%% Convert a literal abstract-form node to its raw Erlang term, for
%% contexts like module attributes whose values are terms, not nodes.
literal(Node) -> {aster_literal, Node}.

decode({aster_literal, Node}) -> erl_parse:normalise(decode(Node));
decode({aster_bit_literal, Line, Bytes}) -> erl_parse:abstract(Bytes, [{line, Line}]);
decode({aster_atom, Name}) -> binary_to_atom(Name, utf8);
decode({aster_tuple, Elements}) -> list_to_tuple([decode(Element) || Element <- Elements]);
decode(Elements) when is_list(Elements) -> [decode(Element) || Element <- Elements];
decode(Value) -> Value.

encode(Forms) ->
    try {ok, term_to_binary(decode(Forms))}
    catch
        error:Reason -> {error, reason_text(Reason)}
    end.

render(Forms) ->
    try
        {ok, unicode:characters_to_binary(
            [io_lib:format("~tw.~n", [decode(Form)]) || Form <- Forms]
        )}
    catch
        error:Reason -> {error, reason_text(Reason)}
    end.

compile(Forms) ->
    try compile:noenv_forms(decode(Forms), [binary, return_errors, return_warnings, debug_info, deterministic]) of
        {ok, Name, Bytes, Warnings} ->
            {ok, {atom_to_binary(Name, utf8), Bytes, messages(Warnings)}};
        {error, Errors, Warnings} ->
            {error, {messages(Errors), messages(Warnings)}}
    catch
        error:Reason -> {error, {[{<<>>, none, none, reason_text(Reason)}], []}}
    end.

messages(Groups) ->
    [
        message(File, Location, Formatter, Detail)
     || {File, Entries} <- Groups,
        {Location, Formatter, Detail} <- Entries
    ].

message(File, Location, Formatter, Detail) ->
    {Line, Column} = case Location of
        {L, C} -> {{some, L}, {some, C}};
        L when is_integer(L) -> {{some, L}, none};
        none -> {none, none}
    end,
    {unicode:characters_to_binary(File), Line, Column,
        unicode:characters_to_binary(Formatter:format_error(Detail))}.

reason_text(Reason) ->
    unicode:characters_to_binary(io_lib:format("~tp", [Reason])).
