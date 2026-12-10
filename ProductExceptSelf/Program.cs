namespace ProductExceptSelf
{
    internal class Program
    {
        static void Main(string[] args)
        {
            var solver = new Solution();
            int[] nums = { 1, 2, 3, 4 };

            int[] result1 = solver.ProductExceptSelfWithArrays(nums);
            int[] result2 = solver.ProductExceptSelfOptimal(nums);

            Console.WriteLine("5.1 (Prefix & Suffix Arrays): " + string.Join(", ", result1));
            Console.WriteLine("5.2 (O(1) Extra Space): " + string.Join(", ", result2));
        }
    }
    
}
