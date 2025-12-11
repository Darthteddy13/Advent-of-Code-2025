defmodule Main.Day1Password do
  @moduledoc """
  Module for solving the password puzzle for day 1 of Advent of Code 2025.
  The puzzle is to find the password that is the calculation of how many time the number 0 is reached in the sequence of numbers provided
  as if inputing the instructions on a rotary lock like one on a safe.
  Part 2 of the puzzle calculates how many times the dial passes 0
  """

  def parse_file(file_path) do
    File.read!(file_path)
    |> String.split("\n")
    |> then(&Enum.map(&1, fn thing -> String.trim_trailing(thing) end))
  end

  def part_1() do
    find_password("lib/main/day_1/day1_instructions.txt")
  end

  def part_2() do
    find_password_again("lib/main/day_1/day1_instructions.txt")
  end

  def find_password_again(file_path) do
    parse_file(file_path)
    |> parse_instruction()
    |> calculate_password_p2()
  end

  def find_password(file_path) do
      parse_file(file_path)
      |> parse_instruction()
      |> calculate_password()
  end

  def calculate_password_p2(instructions) do
    instructions
    |> Enum.reduce({0, 50}, fn instruction, {acc, position} ->
      {position, number_pass_zero} = follow_instruction_again(instruction, position) |> dbg
      {acc + number_pass_zero, position}

    end)
  end

  def calculate_password(instructions) do
    instructions
    |> Enum.reduce({0, 50}, fn instruction, {acc, position} ->
      position = follow_instruction(instruction, position)
      case position do
        0 ->
          {acc + 1, position}
        position -> {acc, position}
      end
    end)
  end

  def parse_instruction(instructions) do
    Enum.map(instructions, fn instruction ->
      case String.next_grapheme(instruction) do
        {"L", number} ->
          {:left, String.to_integer(number)}
        {"R", number} ->
          {:right, String.to_integer(number)}
        _ ->
          {:error, "Invalid instruction"}
      end
    end)
  end

  def follow_instruction_again({:left, amount}, position) do
    div_100 = div(amount, 100)
    dbg {amount, div_100, position}
    movement_remainder = rem(amount, 100)
    new_position = position - movement_remainder

    case new_position do
      x when position == 0 and x == 0 ->
        {0, div_100}

      x when x < 0 ->
        {x + 100, div_100 + 1}

      _ ->
        {new_position, div_100}
      end
    end

  def follow_instruction_again({:right, amount}, position) do
    div_100 = div(amount, 100)
    movement_remainder = rem(amount, 100)
    new_position = position + movement_remainder

    case new_position do
      x when position == 0 and x == 0 ->
        {0, div_100}

      x when x >= 100 ->
        {x - 100, div_100 + 1}

      _ ->
        {new_position, div_100}
      end
    end

  def follow_instruction({:left, amount}, position) do
    movement_remainder = rem(amount, 100)
    new_position = position - movement_remainder

    case new_position do
      x when x < 0 ->
        x + 100

      _ ->
        new_position
    end
  end

  def follow_instruction({:right, amount}, position) do
    movement_remainder = rem(amount, 100)
    new_position = position + movement_remainder

    case new_position do
      x when x >= 100 ->
        x - 100
      _ ->
        new_position
    end
  end
end
