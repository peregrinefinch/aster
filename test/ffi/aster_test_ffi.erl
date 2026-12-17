% SPDX-License-Identifier: Apache-2.0
-module(aster_test_ffi).
-export([compare/2]).

%% Let the parser write the expected tuples. Strip annotations so tests focus
%% on the shape of the tree and can put Erlang source on convenient lines.
compare(Bytes, Source) ->
    {ok, Tokens, _} = erl_scan:string(unicode:characters_to_list(Source)),
    Expected = [without_annotations(Form) || Form <- parse(Tokens, [])],
    Actual = [without_annotations(Form) || Form <- binary_to_term(Bytes)],
    case Expected =:= Actual of
        true -> {ok, nil};
        false ->
            {error, unicode:characters_to_binary(
                io_lib:format("expected ~tp~nfound ~tp", [Expected, Actual]))}
    end.

parse([], []) -> [];
parse([{dot, _} = Dot | Rest], Reversed) ->
    {ok, Form} = erl_parse:parse_form(lists:reverse([Dot | Reversed])),
    [Form | parse(Rest, [])];
parse([Token | Rest], Reversed) -> parse(Rest, [Token | Reversed]).

without_annotations({attribute, Anno, native_record, Fields}) ->
    %% OTP 29's annotation walker visits fields under the traditional tag.
    {attribute, 0, record, Normalized} =
        erl_parse:map_anno(fun(_) -> 0 end, {attribute, Anno, record, Fields}),
    {attribute, 0, native_record, Normalized};
without_annotations(Form) ->
    normalize_record_access(erl_parse:map_anno(fun(_) -> 0 end, Form)).

%% OTP's annotation walker leaves the field atom on record accesses alone.
normalize_record_access({record_field, Line, Base, Name, {atom, _, Field}}) ->
    {record_field, Line, normalize_record_access(Base), Name, {atom, 0, Field}};
normalize_record_access(Term) when is_tuple(Term) ->
    list_to_tuple([normalize_record_access(Item) || Item <- tuple_to_list(Term)]);
normalize_record_access(Term) when is_list(Term) ->
    [normalize_record_access(Item) || Item <- Term];
normalize_record_access(Term) -> Term.
