enum WorkDays {
  MONDAY,
  TUESDAY,
  WEDNESDAY,
  THURSDAY,
  FRIDAY,
};


typedef enum Weekend { SATURDAY, SUNDAY } Weekend_T;


typedef struct object {
  int a;
} object_t;


struct gurk {
  int a;
};
int global_var = 123;
static int static_var = 123;
extern int extern_var;
extern int extern_func(int i);

int my_func(int i);

int main() { return my_func(0); }


int my_func(int i) { return i + 123; }
