using System;
using System.Collections.Generic;
using System.Text;

namespace ProductExceptSelf
{
    public class Solution
    {
        public int[] ProductExceptSelfWithArrays(int[] nums)
        {
            int n = nums.Length;
            int[] prefix = new int[n];
            int[] suffix = new int[n];
            int[] result = new int[n];

            prefix[0] = 1;
            for (int i = 1; i < n; i++)
            {
                prefix[i] = prefix[i - 1] * nums[i - 1];
            }

            suffix[n - 1] = 1;
            for (int i = n - 2; i >= 0; i--)
            {
                suffix[i] = suffix[i + 1] * nums[i + 1];
            }

            for (int i = 0; i < n; i++)
            {
                result[i] = prefix[i] * suffix[i];
            }

            return result;
        }

        // 5.2 - O(1) Extra Space Approach
        // Time Complexity: O(n) — two linear passes over the array of length n.
        // Space Complexity: O(1) extra space — uses only a constant number of variables; output array is excluded.
        public int[] ProductExceptSelfOptimal(int[] nums)
        {
            int n = nums.Length;
            int[] result = new int[n];

            result[0] = 1;
            for (int i = 1; i < n; i++)
            {
                result[i] = result[i - 1] * nums[i - 1];
            }

            int suffix = 1;
            for (int i = n - 1; i >= 0; i--)
            {
                result[i] *= suffix;
                suffix *= nums[i];
            }

            return result;
        }
    }
}
