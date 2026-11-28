using System.ComponentModel;

namespace ConsoleApp4
{
    internal class Program
    {

        static public int[] ProductExceptSelf(int[] nums)
        {
            int[] answer = new int[nums.Length];

            int leftProduct = 1;

            // Prefix Product
            for (int i = 0; i < nums.Length; i++)
            {
                answer[i] = leftProduct;
                leftProduct *= nums[i];
            }

            int rightProduct = 1;

            // Suffix Product
            for (int i = nums.Length - 1; i >= 0; i--)
            {
                answer[i] *= rightProduct;
                rightProduct *= nums[i];
            }

            return answer;
        }
        //[1,1,2,6]
        static void Main(string[] args)
        {
            int[] nums = [1, 2, 3, 4];
            // [24,12,8,6]

            foreach(var i in ProductExceptSelf(nums))
            {
                Console.Write(i+" ");
            }
        }
    }
}
