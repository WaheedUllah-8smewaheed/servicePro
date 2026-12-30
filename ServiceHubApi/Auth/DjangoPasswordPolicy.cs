using System.Text;
using System.Text.RegularExpressions;

namespace ServiceHubApi.Auth;

public static class DjangoPasswordPolicy
{
    private const double MaximumSimilarity = 0.7;

    public static string[] Validate(string email, string password)
    {
        var errors = new List<string>();
        var emailParts = Regex.Split(email, @"[^\p{L}\p{N}_]+")
            .Append(email)
            .Where(part => part.Length >= 3);

        if (emailParts.Any(part => SimilarityRatio(part, password) > MaximumSimilarity))
        {
            errors.Add("The password is too similar to the email.");
        }

        if (password.EnumerateRunes().Count() < 8)
        {
            errors.Add("This password is too short. It must contain at least 8 characters.");
        }

        return errors.ToArray();
    }

    private static double SimilarityRatio(string first, string second)
    {
        first = first.ToLowerInvariant();
        second = second.ToLowerInvariant();

        if (first.Length == 0 || second.Length == 0)
        {
            return 0;
        }

        if (2d * Math.Min(first.Length, second.Length) / (first.Length + second.Length)
            <= MaximumSimilarity)
        {
            return 0;
        }

        var matchingCharacters = 0;
        var ranges = new Stack<(int FirstStart, int FirstEnd, int SecondStart, int SecondEnd)>();
        ranges.Push((0, first.Length, 0, second.Length));

        while (ranges.TryPop(out var range))
        {
            var match = FindLongestMatch(first, second, range);
            if (match.Length == 0)
            {
                continue;
            }

            matchingCharacters += match.Length;
            if (range.FirstStart < match.FirstStart && range.SecondStart < match.SecondStart)
            {
                ranges.Push((
                    range.FirstStart,
                    match.FirstStart,
                    range.SecondStart,
                    match.SecondStart));
            }

            var firstMatchEnd = match.FirstStart + match.Length;
            var secondMatchEnd = match.SecondStart + match.Length;
            if (firstMatchEnd < range.FirstEnd && secondMatchEnd < range.SecondEnd)
            {
                ranges.Push((
                    firstMatchEnd,
                    range.FirstEnd,
                    secondMatchEnd,
                    range.SecondEnd));
            }
        }

        return 2d * matchingCharacters / (first.Length + second.Length);
    }

    private static (int FirstStart, int SecondStart, int Length) FindLongestMatch(
        string first,
        string second,
        (int FirstStart, int FirstEnd, int SecondStart, int SecondEnd) range)
    {
        var previousLengths = new int[range.SecondEnd - range.SecondStart + 1];
        var bestFirstStart = range.FirstStart;
        var bestSecondStart = range.SecondStart;
        var bestLength = 0;

        for (var firstIndex = range.FirstStart; firstIndex < range.FirstEnd; firstIndex++)
        {
            var currentLengths = new int[previousLengths.Length];
            for (var secondIndex = range.SecondStart; secondIndex < range.SecondEnd; secondIndex++)
            {
                if (first[firstIndex] != second[secondIndex])
                {
                    continue;
                }

                var length = previousLengths[secondIndex - range.SecondStart] + 1;
                currentLengths[secondIndex - range.SecondStart + 1] = length;
                if (length > bestLength)
                {
                    bestFirstStart = firstIndex - length + 1;
                    bestSecondStart = secondIndex - length + 1;
                    bestLength = length;
                }
            }

            previousLengths = currentLengths;
        }

        return (bestFirstStart, bestSecondStart, bestLength);
    }
}
