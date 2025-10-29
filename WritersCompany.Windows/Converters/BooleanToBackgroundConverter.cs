using System;
using System.Globalization;
using System.Windows.Data;
using System.Windows.Media;

namespace WritersCompany.Windows.Converters
{
    public class BooleanToBackgroundConverter : IValueConverter
    {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture)
        {
            if (value is bool isSelected && isSelected)
            {
                // Windows blue highlight color
                return new SolidColorBrush(Color.FromRgb(0, 120, 212));
            }
            return new SolidColorBrush(Colors.Transparent);
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture)
        {
            throw new NotImplementedException();
        }
    }
}

