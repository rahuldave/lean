"""Pure integer functions translated into the tutorial's Lean model."""


def cap_to_limit(
    limit: int,  # Integer upper limit.
    requested: int,  # Requested integer value.
) -> int:  # The smaller input.
    """Keep a request that fits, or return the limit."""
    if requested <= limit:
        return requested
    else:
        return limit


def add_two(
    number: int,  # Initial integer.
) -> int:  # Initial integer plus two.
    """Add one twice, giving a small arithmetic contract to verify."""
    return (number + 1) + 1
