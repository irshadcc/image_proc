NVCC := nvcc
CXX := g++

# -arch=sm_xx: Specify the target GPU architecture (e.g., sm_75 for Turing/RTX, sm_86 for Ampere/RTX 30)
# -rdc=true: Enables relocatable device code (required for separate compilation of device code)
# -std=c++17: Specify the C++ standard
NVCCFLAGS := -arch=sm_86 -rdc=true -std=c++17
CXXFLAGS := -O3 -std=c++17
LDFLAGS := -lcudart


IMAGE_PROC_CU_SOURCES := src/cuda/rotate.cu
IMAGE_PROC_CPP_SOURCES := src/main.cpp src/image.cpp src/util.cpp src/parse_args.cpp
IMAGE_PROC_CU_OBJECTS := $(IMAGE_PROC_CU_SOURCES:.cu=.o)
IMAGE_PROC_CPP_OBJECTS := $(IMAGE_PROC_CPP_SOURCES:.cpp=.o)
IMAGE_PROC_EXECUTABLE := image_proc 


%.o: %.cu
	@echo "Compiling $<"
	$(NVCC) $(NVCCFLAGS) -c $< -o $@

%.o: %.cpp
	@echo "Compiling $<"
	$(CXX) $(CXXFLAGS) -c $< -o $@

$(IMAGE_PROC_EXECUTABLE): $(IMAGE_PROC_CU_OBJECTS) $(IMAGE_PROC_CPP_OBJECTS)
	@echo "Linking $@"
	$(NVCC) $^ -o $@ $(LDFLAGS)

all: clean $(IMAGE_PROC_EXECUTABLE)

clean:
	@echo "Cleaning up..."
	@rm -f $(IMAGE_PROC_EXECUTABLE) $(IMAGE_PROC_CPP_OBJECTS) $(IMAGE_PROC_CU_OBJECTS) *.o

.PHONY: clean

