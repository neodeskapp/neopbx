package speech

// Model is a model of the local engine: a ggml file of OpenAI's Whisper
// as the whisper.cpp project publishes it, pinned by its SHA-256.
type Model struct {
	// Name is how the settings and the API name it.
	Name string `json:"name"`
	// File is the file's name in the models folder.
	File string `json:"file"`
	// SizeBytes and SHA256 pin the file.
	SizeBytes int64  `json:"size_bytes"`
	SHA256    string `json:"sha256"`
	// MemoryBytes is about what a job takes in memory with this model.
	MemoryBytes int64 `json:"memory_bytes"`
	// Speed is a rough class of the CPU time a minute of audio takes:
	// fast, medium, slow, slowest. The console explains each.
	Speed string `json:"speed"`
}

// ModelSource is where models are fetched from: the whisper.cpp
// project's model repository, at a fixed revision.
const (
	ModelRepository = "https://huggingface.co/ggerganov/whisper.cpp"
	ModelRevision   = "5359861c739e955e79d9a303bcbc70fb988958b1"
	// ModelLicence is the licence of the weights: OpenAI published
	// Whisper's weights under the MIT licence, and whisper.cpp's
	// conversions keep it.
	ModelLicence = "MIT"
)

// Models are the models an admin can install, smallest first. Only the
// multilingual models are offered: the English-only ones cannot do
// German. The larger two are quantised (q5_0), which halves their size
// and memory for a small loss of accuracy.
var Models = []Model{
	{Name: "tiny", File: "ggml-tiny.bin", SizeBytes: 77691713,
		SHA256: "be07e048e1e599ad46341c8d2a135645097a538221678b7acdd1b1919c6e1b21", MemoryBytes: 400 << 20, Speed: "fast"},
	{Name: "base", File: "ggml-base.bin", SizeBytes: 147951465,
		SHA256: "60ed5bc3dd14eea856493d334349b405782ddcaf0028d4b5df4088345fba2efe", MemoryBytes: 500 << 20, Speed: "fast"},
	{Name: "small", File: "ggml-small.bin", SizeBytes: 487601967,
		SHA256: "1be3a9b2063867b937e64e2ec7483364a79917e157fa98c5d94b5c1fffea987b", MemoryBytes: 1 << 30, Speed: "medium"},
	{Name: "medium-q5_0", File: "ggml-medium-q5_0.bin", SizeBytes: 539212467,
		SHA256: "19fea4b380c3a618ec4723c3eef2eb785ffba0d0538cf43f8f235e7b3b34220f", MemoryBytes: 1500 << 20, Speed: "slow"},
	{Name: "large-v3-turbo-q5_0", File: "ggml-large-v3-turbo-q5_0.bin", SizeBytes: 574041195,
		SHA256: "394221709cd5ad1f40c46e6031ca61bce88931e6e088c188294c6d5a55ffa7e2", MemoryBytes: 1700 << 20, Speed: "slowest"},
}

// ModelByName finds a model of Models.
func ModelByName(name string) (Model, bool) {
	for _, m := range Models {
		if m.Name == name {
			return m, true
		}
	}
	return Model{}, false
}

// URL is where the model's file is fetched from.
func (m Model) URL() string {
	return ModelRepository + "/resolve/" + ModelRevision + "/" + m.File
}
