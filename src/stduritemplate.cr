require "uri"
require "json"

module StdUriTemplate
  VERSION = {{ `shards version`.chomp.stringify }}

  private enum Op
    Undefined
    None
    Plus
    Hash
    Dot
    Slash
    Semicolon
    QMark
    Amp
  end

  private SUBST_TYPE_EMPTY  = "EMPTY"
  private SUBST_TYPE_STRING = "STRING"
  private SUBST_TYPE_LIST   = "LIST"
  private SUBST_TYPE_MAP    = "MAP"

  private def self.validate_literal(c : Char, col : Int32) : Nil
    case c
    when '+', '#', '/', ';', '?', '&', ' ', '!', '=', '$', '|', '*', ':', '~', '-'
      raise ArgumentError.new("illegal character identified in the token at col: #{col}")
    end
  end

  private def self.get_max_char(buffer : IO::Memory, col : Int32) : Int32
    return -1 if buffer.size == 0
    value = buffer.to_s
    return -1 if value.empty?
    value.to_i
  rescue ArgumentError
    raise ArgumentError.new("cannot parse max chars at col: #{col}")
  end

  private def self.get_operator(c : Char, token : IO::Memory, col : Int32) : Op
    case c
    when '+' then Op::Plus
    when '#' then Op::Hash
    when '.' then Op::Dot
    when '/' then Op::Slash
    when ';' then Op::Semicolon
    when '?' then Op::QMark
    when '&' then Op::Amp
    else
      validate_literal(c, col)
      token << c
      Op::None
    end
  end

  def self.expand(template : String, substitutions : Hash) : String
    expand_impl(template, substitutions)
  end

  # ameba:disable Metrics/CyclomaticComplexity
  private def self.expand_impl(template : String, substitutions) : String
    result = IO::Memory.new
    token = IO::Memory.new
    to_token = false
    operator = Op::Undefined
    composite = false
    max_char_buffer = IO::Memory.new
    to_max_char_buffer = false
    first_token = true

    template.each_char_with_index do |character, i|
      case character
      when '{'
        to_token = true
        token.clear
        first_token = true
      when '}'
        if to_token
          max_char = get_max_char(max_char_buffer, i)
          expanded = expand_token(operator, token.to_s, composite, max_char, first_token, substitutions, result, i)
          first_token = false if expanded && first_token
          to_token = false
          token.clear
          operator = Op::Undefined
          composite = false
          to_max_char_buffer = false
          max_char_buffer.clear
        else
          raise ArgumentError.new("failed to expand token, invalid at col: #{i}")
        end
      when ','
        if to_token
          max_char = get_max_char(max_char_buffer, i)
          expanded = expand_token(operator, token.to_s, composite, max_char, first_token, substitutions, result, i)
          first_token = false if expanded && first_token
          token.clear
          composite = false
          to_max_char_buffer = false
          max_char_buffer.clear
        else
          result << character
        end
      else
        if to_token
          case
          when operator.undefined?
            operator = get_operator(character, token, i)
          when to_max_char_buffer
            if character.ascii_number?
              max_char_buffer << character
            else
              raise ArgumentError.new("illegal character identified in the token at col: #{i}")
            end
          else
            case character
            when ':'
              to_max_char_buffer = true
              max_char_buffer.clear
            when '*'
              composite = true
            else
              validate_literal(character, i)
              token << character
            end
          end
        else
          result << character
        end
      end
    end

    raise ArgumentError.new("unterminated token") if to_token
    result.to_s
  end

  private def self.add_prefix(op : Op, result : IO::Memory) : Nil
    case op
    when Op::Hash      then result << '#'
    when Op::Dot       then result << '.'
    when Op::Slash     then result << '/'
    when Op::Semicolon then result << ';'
    when Op::QMark     then result << '?'
    when Op::Amp       then result << '&'
    end
  end

  private def self.add_separator(op : Op, result : IO::Memory) : Nil
    case op
    when Op::Dot, Op::Slash, Op::Semicolon
      case op
      when Op::Dot       then result << '.'
      when Op::Slash     then result << '/'
      when Op::Semicolon then result << ';'
      end
    when Op::QMark, Op::Amp
      result << '&'
    else
      result << ','
    end
  end

  private def self.add_value(op : Op, token : String, value : String, result : IO::Memory, max_char : Int32) : Nil
    case op
    when Op::Plus, Op::Hash
      add_expanded_value("", value, result, max_char, replace_reserved: false)
    when Op::QMark, Op::Amp
      result << token << '='
      add_expanded_value("", value, result, max_char, replace_reserved: true)
    when Op::Semicolon
      result << token
      result << '=' unless value.empty?
      add_expanded_value("", value, result, max_char, replace_reserved: true)
    else
      add_expanded_value("", value, result, max_char, replace_reserved: true)
    end
  end

  private def self.add_value_element(op : Op, token : String, value : String, result : IO::Memory, max_char : Int32) : Nil
    case op
    when Op::Plus, Op::Hash
      add_expanded_value("", value, result, max_char, replace_reserved: false)
    else
      add_expanded_value("", value, result, max_char, replace_reserved: true)
    end
  end

  private def self.surrogate?(str : String) : Bool
    str.each_char do |char|
      return true if char.ord > 0x7F
    end
    false
  end

  private def self.percent_encode(str : String) : String
    result = IO::Memory.new
    str.each_char do |codepoint|
      case codepoint
      when 'A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.', '~'
        result << codepoint
      else
        codepoint.to_s.each_byte do |byte|
          result << '%' << byte.to_s(16, upcase: true).rjust(2, '0')
        end
      end
    end
    result.to_s
  end

  private def self.iprivate?(cp : Char) : Bool
    0xE000 <= cp.ord && cp.ord <= 0xF8FF
  end

  private def self.ucschar?(cp : Char) : Bool
    o = cp.ord
    (0xA0 <= o && o <= 0xD7FF) ||
      (0xF900 <= o && o <= 0xFDCF) ||
      (0xFDF0 <= o && o <= 0xFFEF)
  end

  # ameba:disable Metrics/CyclomaticComplexity
  private def self.add_expanded_value(prefix : String, value : String, result : IO::Memory, max_char : Int32, replace_reserved : Bool) : Nil
    max = max_char
    if max_char == -1 || max_char > value.size
      max = value.size
    end
    reserved_buffer = IO::Memory.new
    to_reserved = false

    if max > 0 && !prefix.empty?
      result << prefix
    end

    value.each_char_with_index do |character, i|
      break if i >= max

      if character == '%' && !replace_reserved
        reserved_buffer.clear
        to_reserved = true
      end

      to_append = character.to_s

      if surrogate?(to_append) || replace_reserved || ucschar?(character) || iprivate?(character)
        to_append = percent_encode(to_append)
      end

      if to_reserved
        reserved_buffer << to_append

        if reserved_buffer.size == 3
          reserved = reserved_buffer.to_s
          encoded = URI.decode(reserved) != reserved

          if encoded
            result << reserved
          else
            result << "%25"
            if reserved.size > 1
              result.write(reserved_buffer.to_slice[1, reserved.size - 1])
            end
          end
          reserved_buffer.clear
          to_reserved = false
        end
      else
        case character
        when ' '
          result << "%20"
        when '%'
          result << "%25"
        else
          result << to_append
        end
      end
    end

    if to_reserved
      result << "%25"
      reserved = reserved_buffer.to_s
      if reserved.size > 1
        result.write(reserved_buffer.to_slice[1, reserved.size - 1])
      end
    end
  end

  private def self.get_substitution_type(value, col : Int32) : String
    if value.nil?
      SUBST_TYPE_EMPTY
    elsif value.is_a?(String) || value.is_a?(Number) || value.is_a?(Bool)
      SUBST_TYPE_STRING
    elsif value.is_a?(Array)
      SUBST_TYPE_LIST
    elsif value.is_a?(Hash)
      SUBST_TYPE_MAP
    else
      raise ArgumentError.new("illegal class passed as substitution, found #{value.class} at col: #{col}")
    end
  end

  private def self.empty?(subst_type : String, value) : Bool
    case subst_type
    when SUBST_TYPE_STRING
      value.nil?
    when SUBST_TYPE_LIST, SUBST_TYPE_MAP
      value.responds_to?(:size) && value.size == 0
    else
      true
    end
  end

  private def self.convert_native_types(value) : String
    value = value.raw if value.is_a?(JSON::Any)
    if value.is_a?(String)
      value
    elsif value.is_a?(Number) || value.is_a?(Bool)
      value.to_s
    else
      raise ArgumentError.new("unrecognized type: #{value.class}")
    end
  end

  private def self.convert_native_list(value : Array) : Array(String)
    value.map { |v| convert_native_types(v) }
  end

  private def self.convert_native_map(value : Hash) : Hash(String, String)
    value.transform_values { |v| convert_native_types(v) }
  end

  private def self.expand_token(
    operator : Op,
    token : String,
    composite : Bool,
    max_char : Int32,
    first_token : Bool,
    substitutions,
    result : IO::Memory,
    col : Int32,
  ) : Bool
    raise ArgumentError.new("found an empty token at col: #{col}") if token.empty?

    value = substitutions[token]?
    return false unless value

    value = value.raw if value.is_a?(JSON::Any)

    subst_type = get_substitution_type(value, col)
    return false if subst_type == SUBST_TYPE_EMPTY || empty?(subst_type, value)

    if first_token
      add_prefix(operator, result)
    else
      add_separator(operator, result)
    end

    if value.is_a?(String) || value.is_a?(Number) || value.is_a?(Bool)
      string_value = convert_native_types(value)
      add_string_value(operator, token, string_value, result, max_char)
    elsif value.is_a?(Array)
      list_value = convert_native_list(value)
      add_list_value(operator, token, list_value, result, max_char, composite)
    elsif value.is_a?(Hash)
      map_value = convert_native_map(value)
      add_map_value(operator, token, map_value, result, max_char, composite)
    end

    true
  end

  private def self.add_string_value(operator : Op, token : String, value : String, result : IO::Memory, max_char : Int32) : Nil
    add_value(operator, token, value, result, max_char)
  end

  private def self.add_list_value(operator : Op, token : String, value : Array(String), result : IO::Memory, max_char : Int32, composite : Bool) : Nil
    first = true
    value.each do |v|
      if first
        add_value(operator, token, v, result, max_char)
        first = false
      else
        if composite
          add_separator(operator, result)
          add_value(operator, token, v, result, max_char)
        else
          result << ','
          add_value_element(operator, token, v, result, max_char)
        end
      end
    end
  end

  private def self.add_map_value(operator : Op, token : String, value : Hash(String, String), result : IO::Memory, max_char : Int32, composite : Bool) : Nil
    raise ArgumentError.new("value trimming is not allowed on Maps") if max_char != -1

    keys = value.keys.sort!
    keys.each_with_index do |k, i|
      v = value[k]

      if composite
        add_separator(operator, result) if i > 0
        add_value_element(operator, token, k, result, max_char)
        result << '='
      else
        if i == 0
          add_value(operator, token, k, result, max_char)
        else
          result << ','
          add_value_element(operator, token, k, result, max_char)
        end
        result << ','
      end
      add_value_element(operator, token, v, result, max_char)
    end
  end
end
